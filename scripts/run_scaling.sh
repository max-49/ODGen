#!/usr/bin/env bash
# Scaling pilot: chain of N awaited async helpers, baseline vs prototype (full), R runs each.
# Usage: ./run_scaling.sh [R] [N ...]     default: R=3, N = 1 5 10 50 100
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; R="${1:-3}"; shift || true; NS="${*:-1 5 10 50 100}"
python3 "$HERE/gen_chain.py" "$HERE/../cases/scale" $NS > /dev/null
for N in $NS; do for KIND in vuln safe; do for CONFIG in baseline full; do for i in $(seq 1 "$R"); do
  CONFIG=$CONFIG CASE_ID="scale_${KIND}_$N" "$HERE/run_case.sh" "$HERE/../cases/scale/chain_${KIND}_$N.js" os_command
done; done; done; done
python3 "$HERE/make_results_table.py" > /dev/null; echo "table: derived/scaling_table.md"
