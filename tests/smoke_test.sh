#!/usr/bin/env bash
# Short reproduction path (~10 s): primary case, control, B1 variant, safe twin, on baseline vs prototype.
# Prints PASS/FAIL per check; exit 1 if any check fails. Runs are saved under raw/ like any other run.
set -uo pipefail
export RAW_ROOT="$(cd "$(dirname "$0")/.." && pwd)/raw/smoke"
HERE="$(cd "$(dirname "$0")" && pwd)"; S="$HERE/../scripts"; C="$HERE/../cases"; FAIL=0
check() {  # config case_id file vul_type expected_verdict
  local got; got=$(CONFIG=$1 CASE_ID=$2 "$S/run_case.sh" "$C/$3" "$4" | sed -E 's/.*-> ([A-Z_]+) .*/\1/')
  if [ "$got" = "$5" ]; then echo "PASS [$1] $2 -> $got"; else echo "FAIL [$1] $2 -> $got (expected $5)"; FAIL=1; fi
}
check baseline P1 P1_await_async_helper.js os_command NOT_DETECTED   # A2 failure reproduces
check full     P1 P1_await_async_helper.js os_command DETECTED       # prototype fixes it (B2)
check nonpromise_only P1 P1_await_async_helper.js os_command DETECTED
check settled_only    P1 P1_await_async_helper.js os_command NOT_DETECTED  # ablation: B2 is what fixes P1
check baseline C1 C1_no_await_sync_helper.js os_command DETECTED     # matched control
check full     C1 C1_no_await_sync_helper.js os_command DETECTED
check baseline r5_new_promise r5_new_promise.js os_command NOT_DETECTED
check full     r5_new_promise r5_new_promise.js os_command DETECTED  # B1
check full     N2s_then_chain_safe N2s_then_chain_safe.js os_command NOT_DETECTED  # no FP on the safe twin
exit $FAIL
