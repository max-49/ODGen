# Pilot: baseline (ODGen-baseline @ c5157ee) vs prototype (ODGen a3-await-sync, ODGEN_AWAIT_MODE=full)

| case_id | role | checker | expected | ground_truth_exec | baseline | baseline_outcome | prototype | prototype_outcome | changed | base_wall_s | proto_wall_s | base_rss_mb | proto_rss_mb | base_graph | proto_graph | proto_await_decisions |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| W0_authors_os_command | regression (known-working) | os_command | vulnerable | authors' label | DETECTED x3 | TP | DETECTED x3 | TP | same | 0.35 | 0.36 | 67.0 | 67.1 | 2951 | 2951 |  |
| P1 | primary A2 failed case | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | DETECTED x3 | TP | CHANGED | 0.31 | 0.32 | 66.6 | 66.9 | 2663 | 2637 | B2_nonpromise:1 |
| C1 | matched control | os_command | vulnerable | VULNERABLE | DETECTED x3 | TP | DETECTED x3 | TP | same | 0.32 | 0.32 | 66.5 | 66.8 | 2634 | 2634 |  |
| P1_babel | existing option on primary | os_command --babel | vulnerable | n/a | NOT_DETECTED x3 | FN | NOT_DETECTED x3 | FN | same | 2.74 | 2.84 | 145.0 | 148.3 | 13497 | 13497 |  |
| r4_await_inline | regression (await inline in sink arg) | os_command | vulnerable | VULNERABLE | DETECTED x3 | TP | DETECTED x3 | TP | same | 0.31 | 0.32 | 66.6 | 66.9 | 2646 | 2626 | B2_nonpromise:1 |
| r5_new_promise | variant (settled modeled Promise) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | DETECTED x3 | TP | CHANGED | 0.31 | 0.31 | 66.7 | 66.8 | 2698 | 2671 | B1_settled:1 |
| r6_await_untainted | regression (await off taint path) | os_command | vulnerable | VULNERABLE | DETECTED x3 | TP | DETECTED x3 | TP | same | 0.31 | 0.33 | 66.7 | 66.9 | 2656 | 2634 | B2_nonpromise:1 |
| r7_promise_no_await | safe control (known baseline FP) | os_command | safe | SAFE | DETECTED x3 | FP | DETECTED x3 | FP | same | 0.31 | 0.32 | 66.6 | 66.8 | 2634 | 2634 |  |
| r8_pp_await | variant (other checker) | proto_pollution | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | DETECTED x3 | TP | CHANGED | 0.34 | 0.27 | 57.3 | 57.5 | 2116 | 2111 | B2_nonpromise:1 |
| r9_pp_noawait | regression (other checker no await) | proto_pollution | vulnerable | VULNERABLE | DETECTED x3 | TP | DETECTED x3 | TP | same | 0.26 | 0.26 | 57.1 | 57.4 | 2107 | 2107 |  |
| V1 | expected limitation (Promise.all unmodeled) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | NOT_DETECTED x3 | FN | same | 0.32 | 0.32 | 66.8 | 66.9 | 2734 | 2707 | B2_nonpromise:1 |
| V1b | A2 loose end (Promise.all no await) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | NOT_DETECTED x3 | FN | same | 0.32 | 0.33 | 66.6 | 66.9 | 2791 | 2791 |  |
| V1c | A2 loose end (array step only) | os_command | vulnerable | VULNERABLE | DETECTED x3 | TP | DETECTED x3 | TP | same | 0.32 | 0.32 | 66.6 | 66.9 | 2651 | 2651 |  |
| N1_promise_resolve | variant (Promise.resolve operand) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | DETECTED x3 | TP | CHANGED | 0.31 | 0.32 | 65.0 | 65.4 | 2615 | 2588 | B1_settled:1 |
| N2_then_chain | expected limitation (pending .then operand) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | NOT_DETECTED x3 | FN | same | 0.32 | 0.32 | 66.6 | 66.8 | 2674 | 2674 | B3_pending:1 |
| N3_await_in_try | variant (try/catch) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | DETECTED x3 | TP | CHANGED | 0.33 | 0.32 | 66.8 | 66.9 | 2674 | 2648 | B2_nonpromise:1 |
| N4_nested_async | variant (two awaits) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | DETECTED x3 | TP | CHANGED | 0.32 | 0.33 | 66.8 | 66.8 | 2765 | 2718 | B2_nonpromise:2 |
| N5_code_exec_await | variant (other checker) | code_exec | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | DETECTED x3 | TP | CHANGED | 0.26 | 0.26 | 56.8 | 57.1 | 2055 | 2028 | B2_nonpromise:1 |
| N5c_code_exec_noawait | matched control for N5 | code_exec | vulnerable | VULNERABLE | DETECTED x3 | TP | DETECTED x3 | TP | same | 0.27 | 0.26 | 56.9 | 57.1 | 2025 | 2025 |  |
| S1_safe_two_awaits | safe control (false-edge check) | os_command | safe | SAFE | NOT_DETECTED x3 | TN | NOT_DETECTED x3 | TN | same | 0.31 | 0.32 | 66.6 | 67.0 | 2726 | 2682 | B2_nonpromise:2 |
| S2_safe_overwrite | safe control (false-edge check) | os_command | safe | SAFE | NOT_DETECTED x3 | TN | NOT_DETECTED x3 | TN | same | 0.33 | 0.32 | 66.6 | 66.9 | 2678 | 2655 | B2_nonpromise:1 |
| SP1_spread_sink | regression (AST_YIELD spread gate) | os_command | vulnerable | VULNERABLE | NOT_DETECTED x3 | FN | NOT_DETECTED x3 | FN | same | 0.31 | 0.32 | 65.0 | 65.4 | 2608 | 2608 |  |
| N2s_then_chain_safe | safe twin of N2 (false-edge check) | os_command | safe | SAFE | NOT_DETECTED x3 | TN | NOT_DETECTED x3 | TN | same | 0.32 | 0.33 | 66.6 | 66.8 | 2679 | 2679 | B3_pending:1 |

Budget: --timeout 120 s per run, flags -m -a -q, same machine. wall_s = mean wall-clock of the whole `uv run python odgen.py` process; rss = mean peak RSS; graph = ODGen's printed 'Graph size', which is the number of EDGES (networkx graph.size(), src/core/graph.py:145-149). Generated by scripts/make_results_table.py.
