# Tests
- `../scripts/demo.sh`: the presentation demo (P1 input, Node ground truth, baseline vs prototype, decision log and edges, ablation, r5). Records in `../raw/demo/` (first run: a test in the Linux VM on 2026-10-27).
- `smoke_test.sh`: the short reproduction path (9 ODGen runs, ~10 s). Expected output: 9 lines starting with PASS.
- Expected outcomes for every case are in `../cases/cases.csv` (column `expected`), established by concrete
  execution in Node (`../scripts/validate.js`, raw records under `../raw/ground_truth/`), not by ODGen.
- Regression: the authors' 6 tests (`odgen_test.py`) are run under every configuration by `../scripts/run_all.sh`
  (records: `../raw/<config>/W0_authors_tests/`); `off` must reproduce `baseline` exactly (verdict and graph size).
- Mechanism check (ablation): configurations `settled_only` and `nonpromise_only`; see `../derived/ablation_table.md`.
