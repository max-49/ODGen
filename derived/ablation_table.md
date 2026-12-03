# Ablation: verdict per configuration (runs collapsed; MIXED if runs disagree)

off = prototype code with the switch off (must equal baseline); settled_only = B1 only (B2 disabled); nonpromise_only = B2 only (B1 disabled); full = B1 + B2.

| case_id | expected | baseline | off | settled_only | nonpromise_only | full |
|---|---|---|---|---|---|---|
| W0_authors_os_command | vulnerable | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| P1 | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 | DETECTED x3 |
| C1 | vulnerable | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| P1_babel | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
| r4_await_inline | vulnerable | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| r5_new_promise | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 |
| r6_await_untainted | vulnerable | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| r7_promise_no_await | safe | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| r8_pp_await | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 | DETECTED x3 |
| r9_pp_noawait | vulnerable | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| V1 | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
| V1b | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
| V1c | vulnerable | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| N1_promise_resolve | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 |
| N2_then_chain | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
| N3_await_in_try | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 | DETECTED x3 |
| N4_nested_async | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 | DETECTED x3 |
| N5_code_exec_await | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | DETECTED x3 | DETECTED x3 |
| N5c_code_exec_noawait | vulnerable | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 | DETECTED x3 |
| S1_safe_two_awaits | safe | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
| S2_safe_overwrite | safe | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
| SP1_spread_sink | vulnerable | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
| N2s_then_chain_safe | safe | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 | NOT_DETECTED x3 |
