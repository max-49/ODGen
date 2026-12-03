#!/usr/bin/env python3
"""Render patches/a3-await-sync.patch (the real `git diff c5157ee 990e91f`) as an HTML appendix with
new-file line numbers and a map from report terms (gate, B1, B2, B3, ...) to exact lines.
The diff text is read from the patch file, never retyped. Usage: python3 render_diff.py
Output: ../patches/a3-await-sync_diff.html (print to PDF for the report appendix)."""
import hashlib, html, os, re
HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "..", "patches")
patch = open(os.path.join(P, "a3-await-sync.patch"), encoding="utf-8").read()
sha = hashlib.sha256(patch.encode()).hexdigest()

# markers: (label, substring that appears on an added line, explanation)
MARKERS = [
    ("Switch", "AWAIT_MODE = os.environ.get", "ODGEN_AWAIT_MODE: full | settled_only | nonpromise_only | off (ablation)"),
    ("Promise test", "def is_modeled_promise", "is the operand a modeled Promise? attributes or __proto__ -> G.promise_prototype"),
    ("B1 helper", "def resolve_settled", "value of an already-fulfilled promise, following nested promises (max 8)"),
    ("Gate", "flag != 'JS_AWAIT_EXPRESSION'", "only real await; spread and yield keep the original path"),
    ("B1", "branch = 'B1_settled'", "settled promise -> its value now (fixes r5, N1)"),
    ("B3", "branch = 'B3_pending' if use_b1", "pending promise -> original then-callback path (N2 stays missed)"),
    ("B2", "branch = 'B2_nonpromise'", "not a promise -> the operand itself (fixes P1, r8, N3, N4, N5)"),
    ("Log", "AWAIT-SYNC mode=", "one main.log line per decision (traceability)"),
    ("Result", "used_objs=list(dict.fromkeys(used))", "resolved objects + operands kept in used_objs -> def-use edges"),
    ("Original path", "def _then_path", "authors' original handler logic, moved into a method"),
    ("v2 marker", "('is_promise', True)", ".then()/.catch() results marked as promises (fixes v1 FP on N2s)"),
]

files, cur, rows, found = [], None, [], {}
for line in patch.splitlines():
    if line.startswith("diff --git"):
        cur = {"name": line.split(" b/")[-1], "rows": []}; files.append(cur); new_no = 0; continue
    if cur is None or line.startswith(("index ", "--- ", "+++ ")):
        continue
    m = re.match(r"@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@(.*)", line)
    if m:
        new_no = int(m.group(1)); cur["rows"].append(("hunk", "", line, "")); continue
    kind = {"+": "add", "-": "del"}.get(line[:1], "ctx")
    num = "" if kind == "del" else str(new_no)
    tag = ""
    if kind == "add":
        for label, needle, _ in MARKERS:
            if needle in line and (label not in found or label == "v2 marker"):
                found.setdefault(label, []).append(f"{cur['name'].split('/')[-1]}:{new_no}"); tag = label
    cur["rows"].append((kind, num, line, tag))
    if kind != "del": new_no += 1

adds = patch.count("\n+") - patch.count("\n+++"); dels = patch.count("\n-") - patch.count("\n---")
css = """body{font-family:-apple-system,Helvetica,Arial,sans-serif;font-size:10.5pt;color:#15202e;margin:24px}
h1{font-size:16pt;margin:0 0 6px} h2{font-size:12pt;margin:18px 0 6px} p{margin:4px 0}
table.map{border-collapse:collapse;font-size:9.5pt;margin:6px 0 10px} table.map td,table.map th{border:1px solid #ccc;padding:3px 6px;text-align:left;vertical-align:top}
.diff{border-collapse:collapse;width:100%;font-family:Menlo,'DejaVu Sans Mono',monospace;font-size:7.6pt;table-layout:fixed}
.diff td{padding:0 4px;white-space:pre-wrap;word-break:break-all;vertical-align:top}
.n{width:34px;color:#7a828c;text-align:right;border-right:1px solid #ddd}.t{width:74px;font-family:Helvetica,Arial,sans-serif;font-size:7.5pt;font-weight:700;color:#1f5f94}
tr.add td.c{background:#e6f4ea} tr.del td.c{background:#fbe9e7} tr.hunk td{background:#eef1f5;color:#4a5568}
tr.tagged td.c{background:#cfe8d6} .mono{font-family:Menlo,'DejaVu Sans Mono',monospace;font-size:9pt}"""
out = [f"<!doctype html><html><head><meta charset='utf-8'><title>A3 source diff</title><style>{css}</style></head><body>",
       "<h1>Appendix A. Source changes to ODGen (A3 prototype)</h1>",
       "<p>Upstream: github.com/Song-Li/ODGen @ <span class='mono'>c5157ee9f560a93364708ff2276dba71d1967cc3</span>. "
       "Prototype: branch <span class='mono'>a3-await-sync</span>, commits <span class='mono'>370be09</span> (v1) and <span class='mono'>990e91f</span> (v2).</p>",
       f"<p>Diff shown: <span class='mono'>patches/a3-await-sync.patch</span> = <span class='mono'>git diff c5157ee 990e91f</span>, "
       f"sha256 <span class='mono'>{sha}</span> (also recorded as odgen_diff_vs_c5157ee_sha256 in every prototype run's meta.txt). "
       f"{len(files)} files, +{adds} / -{dels} lines. Line numbers are in the modified file.</p>",
       "<h2>Where each part of the rule is</h2><table class='map'><tr><th>Report term</th><th>Location (file:line)</th><th>Role</th></tr>"]
for label, _, expl in MARKERS:
    out.append(f"<tr><td><b>{label}</b></td><td class='mono'>{', '.join(found.get(label, ['(not found)']))}</td><td>{html.escape(expl)}</td></tr>")
out.append("</table>")
for f in files:
    out.append(f"<h2 class='mono'>{html.escape(f['name'])}</h2><table class='diff'>")
    for kind, num, text, tag in f["rows"]:
        cls = kind + (" tagged" if tag else "")
        out.append(f"<tr class='{cls}'><td class='n'>{num}</td><td class='t'>{tag}</td><td class='c'>{html.escape(text)}</td></tr>")
    out.append("</table>")
out.append("<p style='margin-top:12px;color:#6a7179'>Generated by scripts/render_diff.py from the patch file. "
           "Regenerate the patch: <span class='mono'>git -C ODGen diff c5157ee9f560a93364708ff2276dba71d1967cc3 a3-await-sync</span>.</p></body></html>")
open(os.path.join(P, "a3-await-sync_diff.html"), "w", encoding="utf-8").write("\n".join(out))
missing = [l for l, _, _ in MARKERS if l not in found]
print("wrote patches/a3-await-sync_diff.html; markers:", {k: v for k, v in found.items()}, "missing:", missing)
