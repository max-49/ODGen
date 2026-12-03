#!/usr/bin/env bash
# Live demo for the A3 presentation. Press Enter between steps; ./demo.sh --no-pause runs straight through.

set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; S="$(cd "$HERE/.." && pwd)"; CASE="$S/cases/P1_await_async_helper.js"
export RAW_ROOT="$S/raw/demo"
PAUSE=1; [ "${1:-}" = "--no-pause" ] && PAUSE=0
step() { echo; printf '\033[1;34m== %s\033[0m\n' "$1"; [ $PAUSE = 1 ] && read -r -p "   [Enter] " _; }
nocolor() { perl -pe 's/\e\[[0-9;]*m//g'; }

run() {  # config case_id file -> prints the verdict line, sets LAST to the run dir
  local line; line=$(CONFIG=$1 CASE_ID=$2 "$HERE/run_case.sh" "$3" "${4:-os_command}"); echo "   $line"
  LAST="$RAW_ROOT/$1/$2/$(echo "$line" | sed -E 's#.*raw/[^ ]*/([^/ ]+)$#\1#')"
}

edges() {  # data-flow edges into the sink line (6) and await decisions, from main.log
  grep -a -E "AWAIT-SYNC|OBJ REACHES.*Line 6\)" "$LAST/main.log" | nocolor | sed 's/^/     /'
  grep -q -a "Line 4 -> Line 6" "$LAST/main.log" || echo "     (no edge from line 4, where dir is defined, into line 6)"
}

step "1. Input: P1, taint goes through await into child_process.exec"
cat -n "$CASE"

step "2. Ground truth without ODGen: run P1 in Node with an injection payload"
CASE_ID=demo_P1 "$HERE/validate_case.sh" "$CASE" os_command | cut -d" " -f1-9

step "3. Baseline ODGen (c5157ee, unmodified)"
run baseline demo_P1 "$CASE"; edges

step "4. Prototype (a3-await-sync, ODGEN_AWAIT_MODE=full)"
run full demo_P1 "$CASE"; edges
echo "     Attack path printed by ODGen:"
nocolor < "$LAST/stderr.txt" | grep -a -E "^Line [0-9]" | head -3 | sed 's/^/       /'

step "5. Mechanism check: switch off one branch at a time"
run settled_only demo_P1 "$CASE"; echo "     ^ B1 only (non-promise branch off): P1 missed again"
run nonpromise_only demo_P1 "$CASE"; echo "     ^ B2 only: P1 detected, so B2 is what fixes P1"

step "6. Other branch: r5 awaits an already-resolved Promise"
run full demo_r5 "$S/cases/r5_new_promise.js"; grep -a "AWAIT-SYNC" "$LAST/main.log" | nocolor | sed 's/^/     /'
echo; echo "Records: $RAW_ROOT"
