# Development smoke runs (not used in any table)
- baseline_P1_smoke/: first run of the new run_case.sh against ODGen-baseline (checks the harness; NOT_DETECTED as in A2).
- dev_P1_await_async_helper/, dev_r5_new_promise/: first two prototype runs (mode full) right after
  implementing await_.py, 2026-10-26 ~22:43 EDT. Both DETECTED on the first attempt. Kept as the record of
  the first execution of the change. The meta.txt field await_sync_decisions had a formatting bug
  ("branch=" prefix) that was fixed in run_case.sh immediately after.
- failed_run_all_1/: first run_all.sh attempt; every run_case.sh call failed with 'Permission denied' (sed -i had dropped the exec bit). Only the authors' tests ran. Fixed with chmod +x; rerun from scratch.
- interrupted_pilot2/: second run_all.sh, started in the background. baseline and full completed and are kept in raw/baseline and raw/full. settled_only and nonpromise_only also completed (moved here so every config in the tables has exactly 3 runs per case; verdicts identical to the kept reruns). The off config was killed mid-way (background jobs on this VM end when the shell call returns; the last P1_babel run has no meta.txt) and was rerun from scratch.
- scale_probe/: single probe run of chain_vuln_100 under full to estimate runtime; it crashed (RecursionError, rc=1). Repeated in the scaling grid.
