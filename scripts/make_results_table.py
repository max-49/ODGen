#!/usr/bin/env python3
"""Build derived tables from cases/cases.csv + raw/<config>/<case_id>/<run>/meta.txt (stdlib only).

Unit of observation: one ODGen run = one (config, case, run) verdict.
Per (config, case) the runs are collapsed to one verdict only if all runs agree; otherwise MIXED.
Outcome vs. the execution ground truth label: TP = vulnerable & DETECTED, FN = vulnerable & NOT_DETECTED,
FP = safe & DETECTED, TN = safe & NOT_DETECTED. A run with status != ok is reported as its status
(timeout / exception / error) and is never counted as TP/TN.
Counts: denominators are the number of distinct cases with that label (no deduplication across
cases; each case file is counted once per config; P1_babel shares P1's file but is a separate config row).
Outputs: derived/pilot_table.{md,csv}, derived/ablation_table.md, derived/summary.md, derived/scaling_table.{md,csv}
"""
import csv, glob, os, statistics
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RAW, DER = os.path.join(ROOT, "raw"), os.path.join(ROOT, "derived")
CONFIGS = ["baseline", "off", "settled_only", "nonpromise_only", "full"]

def meta(path):
    d = {}
    for line in open(path):
        if "=" in line:
            k, v = line.rstrip("\n").split("=", 1); d[k] = v
    return d

def runs(config, case_id):
    out = []
    for d in sorted(glob.glob(os.path.join(RAW, config, case_id, "*"))):
        p = os.path.join(d, "meta.txt")
        if os.path.basename(d)[:1].isdigit() and os.path.exists(p):
            m = meta(p); m["_dir"] = os.path.relpath(d, ROOT); out.append(m)
    return out

def collapse(ms):
    if not ms: return "NOT RUN"
    v = [m["verdict"] if m.get("status") == "ok" else m.get("status", "?").upper() for m in ms]
    return f"{v[0]} x{len(v)}" if len(set(v)) == 1 else "MIXED " + ",".join(v)

def outcome(collapsed, vuln):
    if collapsed.startswith("DETECTED"): return "TP" if vuln else "FP"
    if collapsed.startswith("NOT_DETECTED"): return "FN" if vuln else "TN"
    return collapsed.split(" ")[0]

def mean(xs, fmt):
    xs = [float(x) for x in xs if x not in (None, "")]
    return fmt.format(statistics.mean(xs)) if xs else ""

def ground_truth(case_id):
    vals = sorted(glob.glob(os.path.join(RAW, "ground_truth", case_id, "validate-*")))
    if not vals: return "n/a"
    return open(os.path.join(vals[-1], "stdout.txt")).read().strip().split(" ")[0]

cases = list(csv.DictReader(open(os.path.join(ROOT, "cases", "cases.csv"))))
os.makedirs(DER, exist_ok=True)
rows, abl, counts = [], [], {c: {"TP": 0, "FN": 0, "FP": 0, "TN": 0, "other": 0} for c in CONFIGS}
for c in cases:
    vuln = c["expected"] == "vulnerable"
    gt = ground_truth(c["case_id"]) if not c["file"].startswith("ODGEN:") else "authors' label"
    per = {}
    for cfg in CONFIGS:
        ms = runs(cfg, c["case_id"]); col = collapse(ms)
        per[cfg] = (ms, col, outcome(col, vuln) if ms else "")
        if ms:
            o = per[cfg][2]; counts[cfg][o if o in counts[cfg] else "other"] += 1
    b, f = per["baseline"], per["full"]
    rows.append({
        "case_id": c["case_id"], "role": c["role"], "checker": c["vul_type"] + (" " + c["flags"] if c["flags"] else ""),
        "expected": c["expected"], "ground_truth_exec": gt,
        "baseline": b[1], "baseline_outcome": b[2], "prototype": f[1], "prototype_outcome": f[2],
        "changed": "" if not (b[0] and f[0]) else ("CHANGED" if b[1].split(" ")[0] != f[1].split(" ")[0] else "same"),
        "base_wall_s": mean([m.get("wall_s") for m in b[0]], "{:.2f}"), "proto_wall_s": mean([m.get("wall_s") for m in f[0]], "{:.2f}"),
        "base_rss_mb": mean([int(m["peak_rss_kb"]) / 1024 for m in b[0] if m.get("peak_rss_kb")], "{:.1f}"),
        "proto_rss_mb": mean([int(m["peak_rss_kb"]) / 1024 for m in f[0] if m.get("peak_rss_kb")], "{:.1f}"),
        "base_graph": mean([m.get("graph_size") for m in b[0]], "{:.0f}"), "proto_graph": mean([m.get("graph_size") for m in f[0]], "{:.0f}"),
        "proto_await_decisions": (f[0][0].get("await_sync_decisions", "").strip() if f[0] else ""),
        "raw_baseline": f"raw/baseline/{c['case_id']}/", "raw_prototype": f"raw/full/{c['case_id']}/",
    })
    abl.append([c["case_id"], c["expected"]] + [per[cfg][1] for cfg in CONFIGS])

with open(os.path.join(DER, "pilot_table.csv"), "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
cols = ["case_id", "role", "checker", "expected", "ground_truth_exec", "baseline", "baseline_outcome",
        "prototype", "prototype_outcome", "changed", "base_wall_s", "proto_wall_s", "base_rss_mb", "proto_rss_mb",
        "base_graph", "proto_graph", "proto_await_decisions"]
with open(os.path.join(DER, "pilot_table.md"), "w") as fh:
    fh.write("# Pilot: baseline (ODGen-baseline @ c5157ee) vs prototype (ODGen a3-await-sync, ODGEN_AWAIT_MODE=full)\n\n")
    fh.write("| " + " | ".join(cols) + " |\n|" + "---|" * len(cols) + "\n")
    for r in rows: fh.write("| " + " | ".join(str(r[k]) for k in cols) + " |\n")
    fh.write("\nBudget: --timeout 120 s per run, flags -m -a -q, same machine. wall_s = mean wall-clock of the whole "
             "`uv run python odgen.py` process; rss = mean peak RSS; graph = ODGen's printed 'Graph size', which is the number of EDGES (networkx graph.size(), src/core/graph.py:145-149). "
             "Generated by scripts/make_results_table.py.\n")
with open(os.path.join(DER, "ablation_table.md"), "w") as fh:
    fh.write("# Ablation: verdict per configuration (runs collapsed; MIXED if runs disagree)\n\n")
    fh.write("off = prototype code with the switch off (must equal baseline); settled_only = B1 only (B2 disabled); "
             "nonpromise_only = B2 only (B1 disabled); full = B1 + B2.\n\n")
    fh.write("| case_id | expected | " + " | ".join(CONFIGS) + " |\n|" + "---|" * (len(CONFIGS) + 2) + "\n")
    for a in abl: fh.write("| " + " | ".join(a) + " |\n")
with open(os.path.join(DER, "summary.md"), "w") as fh:
    nv = sum(c["expected"] == "vulnerable" for c in cases); ns = len(cases) - nv
    fh.write(f"# Outcome counts per configuration\n\nDenominators: {nv} vulnerable-labelled and {ns} safe-labelled case rows "
             "(cases/cases.csv; one collapsed verdict per case row).\n\n| config | TP | FN | FP | TN | other (timeout/exception/mixed) |\n|---|---|---|---|---|---|\n")
    for cfg in CONFIGS:
        k = counts[cfg]; fh.write(f"| {cfg} | {k['TP']}/{nv} | {k['FN']}/{nv} | {k['FP']}/{ns} | {k['TN']}/{ns} | {k['other']} |\n")
    fh.write("\n## Authors' regression tests (odgen_test.py) per configuration\n\n")
    for cfg in CONFIGS:
        for d in sorted(glob.glob(os.path.join(RAW, cfg, "W0_authors_tests", "*"))):
            txt = " ".join(l.strip() for p in ("stderr.txt", "stdout.txt") if os.path.exists(os.path.join(d, p))
                           for l in open(os.path.join(d, p)) if l.startswith(("Ran", "OK", "FAILED")))
            fh.write(f"- {cfg}: {txt}  ({os.path.relpath(d, ROOT)})\n")

# scaling: raw/<config>/scale_<vuln|safe>_<N>/
srows = []
for cfg in ("baseline", "full"):
    for d in sorted(glob.glob(os.path.join(RAW, cfg, "scale_*"))):
        cid = os.path.basename(d); _, kind, n = cid.split("_")
        ms = runs(cfg, cid)
        if not ms: continue
        srows.append({"config": cfg, "kind": kind, "N": int(n), "expected": "vulnerable" if kind == "vuln" else "safe",
                      "verdict": collapse(ms), "outcome": outcome(collapse(ms), kind == "vuln"),
                      "mean_wall_s": mean([m.get("wall_s") for m in ms], "{:.2f}"),
                      "mean_rss_mb": mean([int(m["peak_rss_kb"]) / 1024 for m in ms if m.get("peak_rss_kb")], "{:.1f}"),
                      "graph_size": mean([m.get("graph_size") for m in ms], "{:.0f}"),
                      "await_decisions": ms[0].get("await_sync_decisions", "").strip(), "raw": f"raw/{cfg}/{cid}/"})
if srows:
    srows.sort(key=lambda r: (r["kind"], r["N"], r["config"]))
    with open(os.path.join(DER, "scaling_table.csv"), "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(srows[0])); w.writeheader(); w.writerows(srows)
    with open(os.path.join(DER, "scaling_table.md"), "w") as fh:
        ks = list(srows[0]); fh.write("# Scaling pilot: chain of N awaited async helpers (cases/scale/)\n\n")
        fh.write("| " + " | ".join(ks) + " |\n|" + "---|" * len(ks) + "\n")
        for r in srows: fh.write("| " + " | ".join(str(r[k]) for k in ks) + " |\n")
print("wrote", ", ".join(sorted(os.listdir(DER))))
