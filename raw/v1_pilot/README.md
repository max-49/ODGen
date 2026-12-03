# v1 pilot (superseded prototype, kept as evidence)
Runs from 2026-10-26 ~22:48-22:51 EDT (2026-10-27T02:4xZ). Prototype = commit 370be09 (patches/a3-await-sync-v1.patch).
- baseline/: ODGen-baseline @ c5157ee, every case x3 (+ N2s x3 added afterwards).
- full/: prototype v1 (ODGEN_AWAIT_MODE=full), every case x3 (+ N2s x3). Includes run_all log and nohup output.
- derived/v1_snapshot/ holds the tables generated from these runs (before N2s existed in cases.csv).
Finding that led to v2 (notes/decisions.md D-A3-2): v1 DETECTED N2 against the recorded prediction, and
DETECTED the safe twin N2s (false positive). main.log: branch=B2_nonpromise for a pending .then() result.
