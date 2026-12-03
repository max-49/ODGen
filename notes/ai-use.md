# AI use (A3)

Tool: Claude (Anthropic), Claude desktop app (Cowork)

## What Claude did (material uses)
1. Implementation: wrote `await_.py` changes (v1) and the v2 edit to `modeled_js_builtins.py`
   (patches/a3-await-sync.patch) based on Assignment 2 findings, ensuring that new code matches the artifact's style 
   and wires in nicely
2. Wrote the new cases (N*, S*, SP1, N2s, scale/ generator), and the testing scripts based on Assignment 2's scripts
3. Developed an initial draft of the report
4. Drafted decisions.md based on tradeoffs

## How the output was checked
- Ground truth for every case comes from concrete execution in Node (validate.js), independent of ODGen and of Claude's
  predictions; all 39 constructed case files (21 pilot + 18 scale) matched their intended labels.
- off-mode vs pristine baseline: identical verdicts and graph sizes on all 23 pilot cases.
- Authors' 6 regression tests pass under every configuration.
- Predictions were written before the runs and not edited afterwards; the contradicted prediction (N2 under v1)
  is kept and explained (D-A3-2).

## Corrected or rejected AI output
- v1's promise test (Claude's) missed pending `.then()` results and produced a false positive (N2s); fixed in v2.
- Claude's first prediction for N2 under v1 (MISS) was wrong for the reason above.


# AI use log, final project (append-only)

## 2026-11-17 (Claude, Cowork session)
- Scanned SecBench.js (commit 5d36235) package sources for await/Promise use -> secbench_await_scan.csv (heuristic regex scan; 3 near-sink cases read by Claude).
- Wrote scripts/fetch_secbench.sh, run_pkg.sh (adapted from A3 run_case.sh), run_secbench.sh (first attempt; killed by the VM's per-call limit, output kept in raw/_dev/killed_batch_*), run_secbench_chunk.sh, make_secbench_table.py.
- Wrote notes/prediction_secbench.md before any SecBench run.
- Ran baseline vs fix on 136 command/code-injection packages (raw/secbench/seed0), plus an isolated rerun of @thi.ng/egf (raw/secbench_isolated) after an OOM kill in the parallel batch. Determinism checks in raw/_dev/determinism*.
- Drafted the final presentation slides.
- To verify (Massimo): spot-check a few raw meta.txt files against derived/secbench_summary.md; check the egf rerun explanation.
