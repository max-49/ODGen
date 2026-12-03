#!/usr/bin/env bash
# Run ODGen on one case under one configuration and save raw evidence + metadata.
# Usage: CONFIG=<config> [CASE_ID=name] ./run_case.sh <case.js> <vul_type> [--babel]
#   CONFIG = baseline        -> ../../ODGen-baseline (pristine c5157ee; refuses to run if modified)
#            full | settled_only | nonpromise_only | off
#                            -> ../../ODGen (branch a3-await-sync) with ODGEN_AWAIT_MODE=<config>
#   vul_type: os_command | proto_pollution | code_exec | path_traversal | xss | ipt
# Output: ../raw/<config>/<case_id>/<YYYYmmddTHHMMSS>-<pid>/{stdout,stderr,*.log,meta.txt}
set -uo pipefail
CASE="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; VT="$2"; shift 2
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/.." && pwd)"  # repo root: ODGen/ (fix) and ODGen-baseline/ (pristine clone)
CONFIG="${CONFIG:?set CONFIG=baseline|full|settled_only|nonpromise_only|off}"
case "$CONFIG" in
  baseline) ODGEN_DIR="${BASELINE_DIR:-$ROOT/ODGen-baseline}"; unset ODGEN_AWAIT_MODE;;
  full|settled_only|nonpromise_only|off) ODGEN_DIR="${PROTOTYPE_DIR:-$ROOT/ODGen}"; export ODGEN_AWAIT_MODE="$CONFIG";;
  *) echo "unknown CONFIG $CONFIG" >&2; exit 2;;
esac
[ -f "$ODGEN_DIR/odgen.py" ] || { echo "ODGen not found at $ODGEN_DIR (run ./setup_a3.sh)" >&2; exit 1; }
ODGEN_DIR="$(cd "$ODGEN_DIR" && pwd)"
if [ "$CONFIG" = baseline ] && [ -n "$(git -C "$ODGEN_DIR" status --porcelain --untracked-files=no)" ]; then
  echo "baseline checkout $ODGEN_DIR has modified tracked files; refusing" >&2; exit 1; fi
EXTRA=(); if [ "${1:-}" = "--babel" ]; then EXTRA=(--babel "$(dirname "$CASE")"); fi
ID="${CASE_ID:-$(basename "$CASE" .js)}"; RUN="$(date +%Y%m%dT%H%M%S)-$$"
OUT="${RAW_ROOT:-$HERE/../raw}/$CONFIG/$ID/$RUN"; mkdir -p "$OUT"
sha() { if command -v sha256sum >/dev/null; then sha256sum "$@"; else shasum -a 256 "$@"; fi | cut -d' ' -f1; }
# peak memory: GNU time (-v, kB) on Linux, BSD time (-l, bytes) on macOS
if /usr/bin/time -v true >/dev/null 2>&1; then TIMECMD=(/usr/bin/time -v -o "$OUT/time.txt"); else TIMECMD=(/usr/bin/time -l -o "$OUT/time.txt"); fi
cd "$ODGEN_DIR"; rm -rf logs tmp_env; . "$HERE/lib_provenance.sh"
CMD=(uv run --frozen python ./odgen.py "$CASE" -m -a -q -t "$VT" --timeout 120 ${EXTRA[@]+"${EXTRA[@]}"})
START=$(python3 -c 'import time;print(time.time())')
"${TIMECMD[@]}" "${CMD[@]}" > "$OUT/stdout.txt" 2> "$OUT/stderr.txt"; RC=$?
END=$(python3 -c 'import time;print(time.time())')
cp logs/*.log "$OUT/" 2>/dev/null || true
if [ "${#EXTRA[@]}" -gt 0 ] && [ -d tmp_env/babel_env ]; then mkdir -p "$OUT/babel_env" && cp -R tmp_env/babel_env/. "$OUT/babel_env/"; fi
# verdict: same text match as A2; failures are kept and labelled, never dropped
if grep -qE "($VT detected|Prototype pollution detected)" "$OUT/stdout.txt" && ! grep -q "$VT not detected" "$OUT/stdout.txt"; then V=DETECTED; else V=NOT_DETECTED; fi
STATUS=ok
grep -qs "timedout after" "$OUT"/error.log "$OUT"/results.log && STATUS=timeout
grep -qs "Traceback" "$OUT/stderr.txt" && STATUS=exception
[ "$RC" -ne 0 ] && STATUS="error_rc$RC"
if grep -q "Maximum resident" "$OUT/time.txt" 2>/dev/null; then RSS_KB=$(awk -F: '/Maximum resident/{gsub(/ /,"",$2);print $2}' "$OUT/time.txt")
else RSS_KB=$(awk '/maximum resident set size/{print int($1/1024)}' "$OUT/time.txt" 2>/dev/null); fi
cat > "$OUT/meta.txt" <<M
config=$CONFIG
await_mode=${ODGEN_AWAIT_MODE:-n/a (baseline code)}
case_id=$ID
case_file=$CASE
case_sha256=$(sha "$CASE")
vul_type=$VT
command=${ODGEN_AWAIT_MODE:+ODGEN_AWAIT_MODE=$ODGEN_AWAIT_MODE }${CMD[*]}
odgen_dir=$ODGEN_DIR
odgen_commit=$ODGEN_COMMIT
odgen_branch=$ODGEN_BRANCH
odgen_diff_vs_c5157ee_sha256=$ODGEN_DIFF_SHA
odgen_modified_files=$ODGEN_MODIFIED
python=$(uv run --frozen python --version 2>&1)
node=$(node --version)
babel=$(node -e "console.log(require('@babel/core/package.json').version)" 2>/dev/null)
uv_lock_sha256=$(sha uv.lock 2>/dev/null)
host=$(uname -sm)
start_epoch=$START
end_epoch=$END
wall_s=$(python3 -c "print(round($END-$START,3))")
peak_rss_kb=$RSS_KB
graph_size=$(grep -o 'Graph size: [0-9]*' "$OUT/stdout.txt" | tail -1 | awk '{print $3}')
await_sync_decisions=$(grep -o 'branch=[A-Za-z0-9_]*' "$OUT/main.log" 2>/dev/null | cut -d= -f2 | sort | uniq -c | awk '{printf "%s:%s ", $2, $1}')
exit_status=$RC
status=$STATUS
verdict=$V
M
echo "[$CONFIG] $ID [$VT${EXTRA:+ --babel}] -> $V ($STATUS) raw/$CONFIG/$ID/$RUN"
