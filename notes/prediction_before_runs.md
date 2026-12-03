# Predictions recorded before any A3 run (2026-10-26, ~22:50 EDT)

Written after reading the code (await_.py, modeled_js_builtins.py promise functions, esprima/main.js)
and before (a) the prototype was implemented, (b) any new case (N*, S*, SP1, V1b, V1c, scale/) was run
under either baseline or prototype. Predictions drafted by Claude (AI) and reviewed by Massimo; they are
not edited after the runs. Outcomes are compared in derived/ and discussed in the report.

Prototype = rule in patches/a3-await-sync.patch, mode `full`.
B1 = settled-promise branch (operand has fulfilled_with), B2 = non-promise passthrough.

| case | ground truth (expected) | baseline | prototype | reasoning |
|---|---|---|---|---|
| P1 | vulnerable | MISS (A2) | DETECT | operand is plain `dir` object -> B2 |
| C1 | vulnerable | DETECT (A2) | DETECT | no await; untouched |
| P1_babel | vulnerable | MISS (A2) | MISS | regenerator output has no AST_YIELD; change not reached |
| r4 | vulnerable | DETECT (A2) | DETECT | already linked via used_objs |
| r5 | vulnerable | MISS (A2) | DETECT | executor runs synchronously, fulfilled_with set -> B1 |
| r6 | vulnerable | DETECT (A2) | DETECT | await off the taint path |
| r7 | safe | DETECT = FP (A2) | DETECT = FP | no await; FP comes from async return not being wrapped (out of scope) |
| r8 | vulnerable | MISS (A2) | DETECT | same graph edge restored; checker unchanged |
| r9 | vulnerable | DETECT (A2) | DETECT | no await |
| V1 | vulnerable | MISS (A2) | MISS | Promise.all unmodeled: operand is an unknown call result |
| V1b | vulnerable | uncertain (lean MISS) | same as baseline | no await, change not reached |
| V1c | vulnerable | uncertain (lean DETECT) | same as baseline | no await |
| N1 | vulnerable | MISS | DETECT | Promise.resolve sets fulfilled_with synchronously -> B1 |
| N2 | vulnerable | MISS | MISS | .then() result is pending at the await -> fallback (known limit) |
| N3 | vulnerable | MISS | DETECT | same as P1 inside try |
| N4 | vulnerable | MISS | DETECT | B2 at both awaits |
| N5 | vulnerable | MISS | DETECT if N5c is detected by baseline, else MISS | eval sink |
| N5c | vulnerable | uncertain (lean DETECT) | same as baseline | no await |
| S1 | safe | NOT DETECTED | NOT DETECTED | constant reaches sink; no false edge expected |
| S2 | safe | NOT DETECTED | NOT DETECTED (uncertain) | depends on ODGen overwriting `target`'s object on reassignment |
| SP1 | vulnerable | unknown | identical to baseline | rule gated on JS_AWAIT_EXPRESSION flag |
| chain_vuln_N | vulnerable | MISS for all N | DETECT for all N | B2 at every await |
| chain_safe_N | safe | NOT DETECTED | NOT DETECTED | |
| cost | n/a | ~0.16 s per small case | within ~10% of baseline | removes a microtask; adds an attribute lookup |

Ablation (2x2 over branches B1/B2, all other code identical):
| case | off | B1 only (settled_only) | B2 only (nonpromise_only) | full |
|---|---|---|---|---|
| P1 | MISS | MISS | DETECT | DETECT |
| r5 | MISS | DETECT | MISS | DETECT |
| N1 | MISS | DETECT | MISS | DETECT |

## Addendum (2026-10-26 ~22:55 EDT, after the v1 pilot, before N2s was run anywhere)
v1 pilot contradicted the N2 prediction: prototype DETECTED N2 (predicted MISS), and main.log shows
`branch=B2_nonpromise` for the `.then()` result. Reading promise_p_then: the promise it returns is a bare
object with no `__proto__` and no attributes until its microtask runs, so `is_modeled_promise` returns False
and B2 returns the pending promise object itself. The sink then reaches `dir` through statement-level
def-use edges (the `.then` call statement uses the Promise.resolve(dir) promise), not through the value.
If that explanation is right, the detection does not depend on what the callback returns, so:
| case | ground truth | baseline | prototype v1 | prototype v2 (then-results marked as promises) |
|---|---|---|---|---|
| N2s | safe | NOT DETECTED | DETECTED (false positive) | NOT DETECTED |
| N2 | vulnerable | MISS | DETECT (for the wrong reason) | MISS (pending -> B3 fallback, known limit) |
