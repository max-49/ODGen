# Scaling pilot: chain of N awaited async helpers (cases/scale/)

| config | kind | N | expected | verdict | outcome | mean_wall_s | mean_rss_mb | graph_size | await_decisions | raw |
|---|---|---|---|---|---|---|---|---|---|---|
| baseline | safe | 1 | safe | NOT_DETECTED x3 | TN | 0.31 | 66.6 | 2660 |  | raw/baseline/scale_safe_1/ |
| full | safe | 1 | safe | NOT_DETECTED x3 | TN | 0.31 | 66.8 | 2637 | B2_nonpromise:1 | raw/full/scale_safe_1/ |
| baseline | safe | 5 | safe | NOT_DETECTED x3 | TN | 0.35 | 67.5 | 3068 |  | raw/baseline/scale_safe_5/ |
| full | safe | 5 | safe | NOT_DETECTED x3 | TN | 0.36 | 68.0 | 2967 | B2_nonpromise:5 | raw/full/scale_safe_5/ |
| baseline | safe | 10 | safe | NOT_DETECTED x3 | TN | 0.40 | 73.4 | 3578 |  | raw/baseline/scale_safe_10/ |
| full | safe | 10 | safe | NOT_DETECTED x3 | TN | 0.39 | 73.7 | 3402 | B2_nonpromise:10 | raw/full/scale_safe_10/ |
| baseline | safe | 20 | safe | NOT_DETECTED x3 | TN | 0.46 | 83.1 | 4598 |  | raw/baseline/scale_safe_20/ |
| full | safe | 20 | safe | NOT_DETECTED x3 | TN | 0.48 | 84.0 | 4347 | B2_nonpromise:20 | raw/full/scale_safe_20/ |
| baseline | safe | 30 | safe | NOT_DETECTED x3 | TN | 0.52 | 90.5 | 5618 |  | raw/baseline/scale_safe_30/ |
| full | safe | 30 | safe | NOT_DETECTED x3 | TN | 0.59 | 90.8 | 5392 | B2_nonpromise:30 | raw/full/scale_safe_30/ |
| baseline | safe | 40 | safe | NOT_DETECTED x3 | TN | 0.62 | 102.2 | 6638 |  | raw/baseline/scale_safe_40/ |
| full | safe | 40 | safe | NOT_DETECTED x3 | TN | 0.71 | 99.0 | 6537 | B2_nonpromise:40 | raw/full/scale_safe_40/ |
| baseline | safe | 50 | safe | NOT_DETECTED x3 | TN | 0.70 | 99.6 | 7658 |  | raw/baseline/scale_safe_50/ |
| full | safe | 50 | safe | NOT_DETECTED x3 | TN | 0.83 | 107.0 | 7782 | B2_nonpromise:50 | raw/full/scale_safe_50/ |
| baseline | safe | 75 | safe | NOT_DETECTED x3 | TN | 0.93 | 106.8 | 10208 |  | raw/baseline/scale_safe_75/ |
| full | safe | 75 | safe | NOT_DETECTED x3 | TN | 1.30 | 106.8 | 11332 | B2_nonpromise:75 | raw/full/scale_safe_75/ |
| baseline | safe | 100 | safe | ERROR_RC1 x3 | ERROR_RC1 | 1.21 | 117.9 |  |  | raw/baseline/scale_safe_100/ |
| full | safe | 100 | safe | ERROR_RC1 x3 | ERROR_RC1 | 1.25 | 114.3 |  |  | raw/full/scale_safe_100/ |
| baseline | vuln | 1 | vulnerable | NOT_DETECTED x3 | FN | 0.30 | 66.7 | 2663 |  | raw/baseline/scale_vuln_1/ |
| full | vuln | 1 | vulnerable | DETECTED x3 | TP | 0.32 | 67.0 | 2637 | B2_nonpromise:1 | raw/full/scale_vuln_1/ |
| baseline | vuln | 5 | vulnerable | NOT_DETECTED x3 | FN | 0.34 | 67.4 | 3071 |  | raw/baseline/scale_vuln_5/ |
| full | vuln | 5 | vulnerable | DETECTED x3 | TP | 0.34 | 67.8 | 2967 | B2_nonpromise:5 | raw/full/scale_vuln_5/ |
| baseline | vuln | 10 | vulnerable | NOT_DETECTED x3 | FN | 0.38 | 73.6 | 3581 |  | raw/baseline/scale_vuln_10/ |
| full | vuln | 10 | vulnerable | DETECTED x3 | TP | 0.39 | 73.6 | 3402 | B2_nonpromise:10 | raw/full/scale_vuln_10/ |
| baseline | vuln | 20 | vulnerable | NOT_DETECTED x3 | FN | 0.47 | 82.3 | 4601 |  | raw/baseline/scale_vuln_20/ |
| full | vuln | 20 | vulnerable | DETECTED x3 | TP | 0.49 | 83.3 | 4347 | B2_nonpromise:20 | raw/full/scale_vuln_20/ |
| baseline | vuln | 30 | vulnerable | NOT_DETECTED x3 | FN | 0.55 | 89.1 | 5621 |  | raw/baseline/scale_vuln_30/ |
| full | vuln | 30 | vulnerable | DETECTED x3 | TP | 0.59 | 92.1 | 5392 | B2_nonpromise:30 | raw/full/scale_vuln_30/ |
| baseline | vuln | 40 | vulnerable | NOT_DETECTED x3 | FN | 0.62 | 99.6 | 6641 |  | raw/baseline/scale_vuln_40/ |
| full | vuln | 40 | vulnerable | DETECTED x3 | TP | 0.71 | 98.6 | 6537 | B2_nonpromise:40 | raw/full/scale_vuln_40/ |
| baseline | vuln | 50 | vulnerable | NOT_DETECTED x3 | FN | 0.69 | 99.9 | 7661 |  | raw/baseline/scale_vuln_50/ |
| full | vuln | 50 | vulnerable | DETECTED x3 | TP | 0.86 | 103.3 | 7782 | B2_nonpromise:50 | raw/full/scale_vuln_50/ |
| baseline | vuln | 75 | vulnerable | NOT_DETECTED x3 | FN | 0.88 | 107.6 | 10211 |  | raw/baseline/scale_vuln_75/ |
| full | vuln | 75 | vulnerable | DETECTED x3 | TP | 1.23 | 106.3 | 11332 | B2_nonpromise:75 | raw/full/scale_vuln_75/ |
| baseline | vuln | 100 | vulnerable | ERROR_RC1 x3 | ERROR_RC1 | 1.26 | 118.0 |  |  | raw/baseline/scale_vuln_100/ |
| full | vuln | 100 | vulnerable | ERROR_RC1 x3 | ERROR_RC1 | 1.27 | 117.5 |  |  | raw/full/scale_vuln_100/ |
