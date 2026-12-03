#!/usr/bin/env bash
# Ground truth for one case by running it in Node inside a throwaway temp dir; saves raw output.
# Usage: [CASE_ID=name] ./validate_case.sh <case.js> <os_command|proto_pollution|code_exec>
# Output: ../raw/ground_truth/<case_id>/validate-<ts>-<pid>/
set -uo pipefail
CASE="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; VT="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"
ID="${CASE_ID:-$(basename "$CASE" .js)}"; OUT="${RAW_ROOT:-$HERE/../raw}/ground_truth/$ID/validate-$(date +%Y%m%dT%H%M%S)-$$"; mkdir -p "$OUT"
TMP="$(mktemp -d)"; cd "$TMP"
{ echo "case_id=$ID"; echo "case_file=$CASE"; echo "vul_type=$VT"; echo "node=$(node --version)";
  echo "command=node scripts/validate.js $CASE $VT $TMP/INJECTED"; echo "start=$(date -u +%FT%TZ)"; } > "$OUT/meta.txt"
node "$HERE/validate.js" "$CASE" "$VT" "$TMP/INJECTED" > "$OUT/stdout.txt" 2> "$OUT/stderr.txt"; echo "exit_status=$?" >> "$OUT/meta.txt"
echo "end=$(date -u +%FT%TZ)" >> "$OUT/meta.txt"
rm -rf "$TMP"
echo "$ID ground truth: $(cat "$OUT/stdout.txt")  raw: raw/ground_truth/$ID/$(basename "$OUT")"
