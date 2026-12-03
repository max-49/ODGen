# Technical decisions and change record (A3)

Times are America/New_York (EDT); raw run directories use UTC (2026-10-27T02:xxZ = 2026-10-26 22:xx EDT).

## D-A3-1 Gate the rule on the `JS_AWAIT_EXPRESSION` flag  [2026-10-26 ~22:35]
- Observation (code reading): `src/esprima/main.js:555-568` maps `AwaitExpression`, `YieldExpression` **and**
  `SpreadElement` to the same `AST_YIELD` node type; only the flag differs (`JS_AWAIT_EXPRESSION`, `JS_YIELD`,
  `JS_SPREAD_ELEMENT`). `HandleAwait` therefore also handles spread and yield in the baseline.
- Decision: apply B1/B2 only when `flags:string[] == 'JS_AWAIT_EXPRESSION'`; spread and yield keep the original path.
  Reason: JS semantics differ (`...arr` yields elements, `yield v` produces a generator value), so returning the operand
  would be wrong for them and would widen the change beyond the A2 boundary.
- Test: SP1_spread_sink (`cp.exec(...args)`). Result: baseline NOT_DETECTED x3, full NOT_DETECTED x3, no AWAIT-SYNC
  line in main.log (raw/full/SP1_spread_sink/). Prototype unchanged on spread, as intended.
- Side finding: baseline misses SP1 (execution says VULNERABLE). Spread loses taint through the same handler. Not fixed
  in A3 (different semantics); listed as remaining work.

## D-A3-2 v1 classified pending `.then()` results as plain values -> v2 marks them  [2026-10-26 ~22:50-22:53]
- v1 (commit 370be09) recognised a promise by `__proto__ -> G.promise_prototype` or the `executors/fulfilled_with/
  rejected_with` attributes. Prediction recorded before the run (notes/prediction_before_runs.md): N2 MISS.
- v1 result: N2 DETECTED x3 (raw/v1_pilot/full/N2_then_chain/), main.log `branch=B2_nonpromise`. Contradicts prediction.
- Explanation: `modeled_js_builtins.promise_p_then` returns `G.add_obj_node(caller_ast, None, None)`: no `__proto__`,
  no attributes until its microtask runs. B2 returned the pending promise object itself; the sink then reached `dir`
  through statement-level def-use edges (the `.then` call statement uses the `Promise.resolve(dir)` promise), not
  through the resolved value.
- Alternative explanation considered: "N2 is detected because B2 correctly forwards the value". Test that separates them:
  safe twin N2s whose callback returns the constant '/tmp' (written and predicted before running, addendum in
  prediction_before_runs.md). If the value were forwarded correctly, N2s would be NOT_DETECTED.
- Result: v1 N2s DETECTED x3 = false positive (raw/v1_pilot/full/N2s_then_chain_safe/); ground truth SAFE
  (raw/ground_truth/N2s_then_chain_safe/). The alternative explanation is rejected.
- Change (v2, commit 990e91f, patches/v1-to-v2.patch): `promise_p_then` / `promise_p_catch` set `is_promise=True` on
  their result; `is_modeled_promise` checks it. Only await_.py reads the attribute (off == baseline still holds:
  0 verdict/graph-size differences over 23 cases, see README check).
- v2 result: N2 NOT_DETECTED x3 (`branch=B3_pending`, the predicted known limit), N2s NOT_DETECTED x3 (TN).
  Trade-off: one fewer detection (N2, a real vulnerability) in exchange for removing an unsound one (N2s).
- Rejected alternative fix: give then-results a real `__proto__`. That would also make chained `.then().then()` calls
  resolve in non-await code, changing behaviour outside the A2 boundary and the meaning of the ablation.

## D-A3-3 Separate pristine baseline checkout plus an in-code switch  [2026-10-26 ~22:30]
- Baseline numbers come from `ODGen-baseline/` (plain clone at c5157ee, run_case.sh refuses if modified).
- The prototype has `ODGEN_AWAIT_MODE=off|settled_only|nonpromise_only|full`. `off` is used only as a check that the
  switch is faithful: off vs baseline gives identical verdict and graph size on all 23 cases.
- First tried `git worktree`; replaced by a plain clone because the worktree stored absolute paths of the Linux VM,
  which would break git on the macOS side.

## D-A3-4 Keep the operand in `used_objs`; return the operand object itself (aliasing) for B2  [2026-10-26 ~22:40]
- Question from A2: is aliasing enough for `build_df_by_def_use`, or is an explicit edge needed?
- Check: derived/edge_trace.md. full P1 gets `OBJ REACHES 42 -> 68 (Line 4 -> Line 6)` by the `dir` objects, the same
  edge shape as the matched control C1 (`42 -> 67 (Line 4 -> Line 6)`); baseline P1 has no edge from line 4 into the
  sink line. No extra edge construction was needed.

## D-A3-5 Why r4 (inline await) was already detected  [2026-10-26 ~23:00]  (A2 open question)
- Hypothesis from A2: the baseline handler returns the operand in `used_objs`, and the def-use callback runs on the
  statement that contains the await. When the await sits inside the sink statement, that is enough.
- Evidence: derived/edge_trace.md, baseline r4: `OBJ REACHES 42 -> 58 (Line 3 -> Line 4)` into the sink line by the
  `dir` objects, with no AWAIT-SYNC involvement. In P1 the same edge lands on the assignment line 5, and `target` gets no
  object, so nothing links line 4 to the sink on line 6. Hypothesis supported.

## D-A3-6 Scaling dimension and the N=100 failure  [2026-10-26 ~23:00]
- Dimension: number of awaited async helpers in a chain (scripts/gen_chain.py), N = 1,5,10,20,30,40,50,75,100.
- Both baseline and prototype exit with `RecursionError` (rc=1) at N=100 (3/3 each, raw/*/scale_*_100/). This is ODGen's
  recursive interpreter hitting Python's default recursion limit, independent of the change. Reported as an
  unsuccessful run, not dropped. Not fixed (raising the limit would change the baseline too).

## D-A3-7 Correction: ODGen's "Graph size" counts edges, not nodes  [2026-10-27]
- The report draft and slides called the printed `Graph size` a node count. `src/core/graph.py:145-149`
  returns `self.graph.size()`, which for a networkx graph is the number of edges.
- Check: scripts/graph_diff.sh exports both full graphs for P1 (`--export all`). Baseline 1830 nodes / 2663 edges,
  prototype 1817 nodes / 2637 edges (derived/graph_diff_P1.md, raw/graph_export/P1_await_async_helper/).
- Of the -26 edges: +2 OBJ_REACHES (42 -> 68, the restored data flow); the rest is the then-callback machinery the
  baseline builds for every await (pythonCallback function, its CFG entry/exit, the `.then` call, lookups) and the
  prototype no longer builds when B1/B2 resolves the await. `target` points to `undefined` (obj 1446) in the
  baseline and to the `dir` object (1673) in the prototype.
