#!/usr/bin/env bash
# Ground truth (Node execution, independent of ODGen) for every constructed case and the scaling cases.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; CASES="$HERE/../cases"
tail -n +2 "$CASES/cases.csv" | while IFS=, read -r ID FILE VT FLAGS ROLE EXP ORIGIN; do
  case "$FILE" in ODGEN:*) continue;; esac; [ -n "$FLAGS" ] && continue
  CASE_ID="$ID" "$HERE/validate_case.sh" "$CASES/$FILE" "$VT"
done
for F in "$CASES"/scale/chain_*.js; do "$HERE/validate_case.sh" "$F" os_command; done
