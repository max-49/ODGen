# When `await` breaks the graph: restoring data flow through async code in ODGen

CSEC 759 (Advanced Software Security Analysis, RIT, Fall 2026) final project — Massimo (mrm8990).

[ODGen](https://github.com/Song-Li/ODGen) (Li et al., USENIX Security 2022) finds Node.js package vulnerabilities by
building an Object Dependence Graph and querying it for data flow from attacker input to sinks. It loses a tainted
value whenever the value passes through `await`:

```js
var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var target = await normalize(dir);   // ODGen: target -> undefined
  cp.exec('ls ' + target);             // injectable in Node, not reported by ODGen
};
```

This project changes one ODGen handler so that `await` evaluates immediately when its value is already determined:
to a settled promise's fulfilled value (**B1**) or to a non-promise operand itself (**B2**); pending promises keep the
original path (**B3**). No sink list, checker or query changes (+110/−1 lines in two files).

| Result | Baseline (c5157ee) | Fix |
|---|---|---|
| Pilot, 19 vulnerable cases detected | 7 | 14 |
| Pilot, 4 safe cases flagged | 1 | 1 (same case) |
| SecBench.js, 136 real packages detected | 87 | 87 (0 verdicts changed) |
| SecBench.js mean wall time (112 packages) | 1.41 s | 1.40 s |
| Await chains detected (N = 1–75, 8 lengths) | 0/8 | 8/8 |

Full write-up: [`report/final_report.pdf`](report/final_report.pdf) · slides: [`slides/final_presentation.pdf`](slides/final_presentation.pdf)

## Repository layout

| Path | Contents |
|---|---|
| `ODGen/` | The modified ODGen (upstream c5157ee + this project's change). The change itself: `ODGen/src/plugins/internal/handlers/await_.py` and `ODGen/src/plugins/internal/modeled_js_builtins.py` (lines ~1930, ~1957); the same change as a patch in `patches/a3-await-sync.patch`. |
| `scripts/` | Setup, experiment runners and table builders (see below) |
| `tests/smoke_test.sh` | 9-check reproduction path (~10 seconds) |
| `cases/` | 23 pilot cases (`cases.csv` lists role, checker and expected label) and generated scaling chains (`cases/scale/`) |
| `secbench/` | SecBench.js package list used (`secbench_list.tsv`) and the `await` prevalence scan (`secbench_await_scan.csv`) |
| `environment/` | Pinned Python (`pyproject.toml`, `uv.lock`) and Node (`node/`) dependencies, and `notes.txt` on deviations from the artifact's installer |
| `raw/` | One directory per run with `meta.txt` (command, commit, diff hash, versions, host, status, verdict, time, RSS, graph size, await decisions), stdout/stderr and ODGen logs. Failed, timed-out and interrupted runs are kept (`raw/_dev/`). |
| `derived/` | Tables built from `raw/` only: `summary.md`, `pilot_table.md`, `ablation_table.md`, `scaling_table.md`, `graph_diff_P1.md`, `secbench_summary.md`, `secbench_runs.csv` |
| `notes/` | Decision log (`decisions.md`), predictions written before runs (`prediction_before_runs.md`, `prediction_secbench.md`), AI-use log (`ai-use.md`) |
| `patches/` | Final patch, v1 patch and v1→v2 patch |
| `docs/a3/` | Assignment 3 report and README (prototype milestone) |
| `report/`, `slides/` | Final report and presentation |

## Requirements

git, [uv](https://docs.astral.sh/uv/) (installs Python 3.11 itself), Node.js ≥ 18 with npm, GNU `time` (`/usr/bin/time`).
All reported runs: Linux aarch64 VM (4 vCPU, 3 GB RAM) on Apple Silicon, Python 3.11.17, Node 22.23.4,
networkx 3.6.1, esprima 4.0.1, Babel 7.29.7. ODGen needs roughly 100 MB RAM per pilot case; a few SecBench.js
packages need up to 3 GB.

## Setup (~3 minutes)

```bash
scripts/setup_a3.sh
```

This clones the pristine baseline into `ODGen-baseline/` (Song-Li/ODGen @ c5157ee, never modified; the harness refuses to
run it if tracked files change), installs the pinned dependencies into both checkouts, and runs the authors' 6 tests in
each (expected: `Ran 6 tests ... OK`).

## Quick check (~10 seconds)

```bash
tests/smoke_test.sh
```

Expected output (exit status 0):

```
PASS [baseline] P1 -> NOT_DETECTED
PASS [full] P1 -> DETECTED
PASS [nonpromise_only] P1 -> DETECTED
PASS [settled_only] P1 -> NOT_DETECTED
PASS [baseline] C1 -> DETECTED
PASS [full] C1 -> DETECTED
PASS [baseline] r5_new_promise -> NOT_DETECTED
PASS [full] r5_new_promise -> DETECTED
PASS [full] N2s_then_chain_safe -> NOT_DETECTED
```

`scripts/demo.sh` walks through P1 step by step: Node ground truth, baseline, fix, and the ablation.

## Reproducing the results

Configurations: `CONFIG=baseline` runs `ODGen-baseline/`; `full | settled_only | nonpromise_only | off` run `ODGen/`
with `ODGEN_AWAIT_MODE` set (B1+B2 | B1 only | B2 only | change disabled).

| Experiment | Command | Time (4 vCPU) | Output |
|---|---|---|---|
| One case | `CONFIG=full scripts/run_case.sh cases/P1_await_async_helper.js os_command` | ~1 s | `raw/full/P1_await_async_helper/<ts>/` |
| Ground truth (Node, no ODGen) | `scripts/run_ground_truth.sh` | < 1 min | `raw/ground_truth/` |
| Pilot + ablation, 3 runs | `scripts/run_all.sh 3` | ~3 min | `derived/pilot_table.md`, `ablation_table.md`, `summary.md` |
| Scaling chains, 3 runs | `scripts/run_scaling.sh 3 1 5 10 20 30 40 50 75 100` | ~3 min | `derived/scaling_table.md` |
| P1 graph comparison | `scripts/graph_diff.sh cases/P1_await_async_helper.js os_command > derived/graph_diff_P1.md` | < 1 min | `derived/graph_diff_P1.md`, `raw/graph_export/` |
| SecBench.js packages | `CLASSES="command-injection code-injection" scripts/fetch_secbench.sh` | ~3 min | `~/secbench_pkgs/` (npm downloads) |
| | `scripts/make_workers.sh` | < 1 min | 4+4 ODGen copies in `~/work/` |
| | `SEED=0 scripts/run_secbench_chunk.sh` (repeat until `pending=0`) | ~15 min | `raw/secbench/seed0/` |
| | `python3 scripts/make_secbench_table.py` | seconds | `derived/secbench_summary.md`, `secbench_runs.csv` |

SecBench.js runs use package mode (`--nodejs -a -q`), `--timeout 60` with a 75 s hard wall cap, and
`PYTHONHASHSEED=0` for both versions (ODGen's package mode explores in hash order; see the report, Section 6.2).
`run_secbench_chunk.sh` is resumable because the VM used imposed a per-command time limit. One package
(@thi.ng/egf) was rerun alone after an out-of-memory kill in the parallel batch (`raw/secbench_isolated/`).

To keep the repository small, ODGen log files over 1 MB in `raw/secbench*` were replaced by `<name>.TRIMMED.txt`
(original size and sha256, every AWAIT-SYNC line, first and last 100 lines), listed in `raw/secbench/TRIMMED.tsv`
(`scripts/trim_copy_raw.py`). `meta.txt`, stdout and stderr of every run are complete.

## Data provenance

* **Pilot cases** were written for this project (A2/A3). Expected labels come from executing each case in Node with
  an injection payload (`scripts/validate.js`), never from ODGen. They were written alongside the rule and are a
  development set.
* **SecBench.js** ([cristianstaicu/SecBench.js](https://github.com/cristianstaicu/SecBench.js), commit `5d36235`):
  136 command- and code-injection package versions downloaded from npm. Labels are SecBench.js's; its exploits were
  not re-executed. Not used during development.
* **Scaling chains** are generated by `scripts/gen_chain.py`.

**Which code produced which runs.** Every `meta.txt` records `odgen_diff_vs_c5157ee_sha256`, a hash of the source
diff against upstream. A3 pilot, ablation and scaling runs used commit 990e91f (`0909b502…`); the SecBench.js runs and
later smoke tests used master badd818 / this repository (`f1d9068d…`). The two differ only in one comment line in
`await_.py` (commit 235fda9). Baseline runs record the hash of an empty diff (`e3b0c442…`).

## Attribution and license

* `ODGen/` is ODGen by Song Li, Mingqing Kang, Jianwei Hou and Yinzhi Cao (GPL-3.0), forked from
  [Song-Li/ODGen](https://github.com/Song-Li/ODGen) at c5157ee. This project's modifications are confined to the two
  files named above (`git diff c5157ee -- src` before the move into `ODGen/`; `patches/a3-await-sync.patch`). The
  modified code is distributed under the same license.
* SecBench.js supplies the package list and labels; package sources come from the npm registry and are not
  redistributed here.
* AI assistance (Claude, Anthropic) is documented in `notes/ai-use.md`, including what was checked and how.
