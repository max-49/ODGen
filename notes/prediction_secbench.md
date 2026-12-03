# Predictions before the SecBench.js runs (written 2026-11-17 07:28 UTC, before any ODGen run on these packages; do not edit)

Written by Claude (AI assistant) at Massimo's request, from the source scan in secbench_await_scan.csv,
before running either configuration. Disclosed in notes/ai-use.md.

Scope: SecBench.js (commit 5d36235) command-injection (96 versions downloadable of 101) and code-injection (40)
entries, analysed with `odgen.py <package dir> --nodejs -a -q -t <os_command|code_exec> --timeout 120`,
baseline = ODGen-baseline @ c5157ee, fix = max-49/ODGen master (badd818, merge of a3-await-sync), ODGEN_AWAIT_MODE=full.

1. Verdicts: identical between baseline and fix on every package. The scan found no package where a tainted value
   flows through an await result (3 near-sink awaits read by hand: kill-port-process, async-git, clamscan).
2. Graph size (edges) identical on every package with no `await` in analysed code; may differ (either direction,
   small) on the 11 cmd/code packages whose source contains `await`.
3. AWAIT-SYNC decisions logged only for packages whose analysed files contain `await`.
4. Status (ok / timeout / error): same in both configurations for each package; no new timeouts or exceptions
   introduced by the fix.
5. Detection rate of the baseline will be well below 100% (Graph.js reports ODGen recall 0.50 on VulcaN+SecBench.js),
   and the fix will not raise it on this set.
