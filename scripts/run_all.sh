#!/usr/bin/env bash
# Pilot: every case in cases/cases.csv, N runs (default 3) per configuration, plus the authors' 6
# regression tests per configuration, then build derived tables. Ground truth: ./run_ground_truth.sh
# Usage: [CONFIGS="baseline full settled_only nonpromise_only off"] ./run_all.sh [N]
set -uo pipefail
N="${1:-3}"
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/.." && pwd)"; CASES="$HERE/../cases"  # ROOT = repo root: ODGen/ (fix), ODGen-baseline/ (pristine)
CONFIGS="${CONFIGS:-baseline full settled_only nonpromise_only off}"
LOG="$HERE/../raw/run_all-$(date +%Y%m%dT%H%M%S).log"
echo "run_all start=$(date -u +%FT%TZ) N=$N CONFIGS=$CONFIGS host=$(uname -sm)" | tee -a "$LOG"
for CONFIG in $CONFIGS; do
  if [ "$CONFIG" = baseline ]; then D="$ROOT/ODGen-baseline"; MODE=; else D="$ROOT/ODGen"; MODE="$CONFIG"; fi
  # authors' regression tests (W0) under this configuration
  OUT="$HERE/../raw/$CONFIG/W0_authors_tests/$(date +%Y%m%dT%H%M%S)-$$"; mkdir -p "$OUT"
  ( cd "$D" && rm -rf logs tmp_env
    { echo "config=$CONFIG"; echo "command=${MODE:+ODGEN_AWAIT_MODE=$MODE }uv run --frozen python ./odgen_test.py";
      echo "odgen_dir=$D"; echo "odgen_commit=$(git rev-parse HEAD)"; echo "start=$(date -u +%FT%TZ)"; } > "$OUT/meta.txt"
    if [ -n "$MODE" ]; then export ODGEN_AWAIT_MODE="$MODE"; else unset ODGEN_AWAIT_MODE; fi
    uv run --frozen python ./odgen_test.py > "$OUT/stdout.txt" 2> "$OUT/stderr.txt"; echo "exit_status=$?" >> "$OUT/meta.txt"
    echo "end=$(date -u +%FT%TZ)" >> "$OUT/meta.txt" )
  echo "[$CONFIG] W0 authors' tests: $(grep -hE '^(Ran|OK|FAILED)' "$OUT/stderr.txt" "$OUT/stdout.txt" | tr '\n' ' ')" | tee -a "$LOG"
  tail -n +2 "$CASES/cases.csv" | while IFS=, read -r ID FILE VT FLAGS ROLE EXP ORIGIN; do
    case "$FILE" in ODGEN:*) F="$D/${FILE#ODGEN:}";; *) F="$CASES/$FILE";; esac
    for i in $(seq 1 "$N"); do CONFIG="$CONFIG" CASE_ID="$ID" "$HERE/run_case.sh" "$F" "$VT" $FLAGS | tee -a "$LOG"; done
  done
done
echo "run_all end=$(date -u +%FT%TZ)" | tee -a "$LOG"
python3 "$HERE/make_results_table.py" > /dev/null && echo "tables: derived/pilot_table.md derived/ablation_table.md"
