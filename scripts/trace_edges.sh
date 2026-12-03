#!/usr/bin/env bash
# Mechanism trace: list ODGen's def-use data-flow edges ("OBJ REACHES" in main.log) that end at the sink
# statement, plus the prototype's AWAIT-SYNC decisions, for selected cases and configs (first run of each).
# Usage: ./trace_edges.sh > ../derived/edge_trace.md
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; S="$HERE/.."
echo "# Data-flow edges into the sink statement (from main.log, first run per config)"; echo
for C in P1 C1 r4_await_inline r5_new_promise N2_then_chain N2s_then_chain_safe; do
  FILE=$(grep "^$C," "$S/cases/cases.csv" | cut -d, -f2)
  L=$(grep -n "cp.exec" "$S/cases/$FILE" | head -1 | cut -d: -f1)
  echo "## $C ($FILE, sink on line $L)"; echo '```'
  for CFG in baseline settled_only nonpromise_only full; do
    D=$(ls -d "$S/raw/$CFG/$C"/*/ 2>/dev/null | head -1); [ -z "$D" ] && continue
    echo "[$CFG] $(grep '^verdict=' "$D/meta.txt")  raw/${D#$S/raw/}"
    sed 's/\x1b\[[0-9;]*m//g' "$D/main.log" | grep -E "AWAIT-SYNC|OBJ REACHES .*Line $L\)" | sed 's/^/    /'
  done; echo '```'; echo
done
