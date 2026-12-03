#!/usr/bin/env bash
# Run ODGen on one npm package directory under one configuration (package mode: --nodejs -a), keep raw evidence + metadata.
# Adapted from submission/scripts/run_case.sh (A3). Usage:
#   CONFIG=baseline|full|settled_only|nonpromise_only|off [BASELINE_DIR=..] [PROTOTYPE_DIR=..] [TIMEOUT=120] [WALL=600] \
#   ./run_pkg.sh <package dir> <vul_type> <case_id>
# Output: $RAW_ROOT/<config>/<case_id>/<UTC ts>-<pid>/{stdout,stderr,*.log,time.txt,meta.txt}
set -uo pipefail
PKG="$(cd "$1" && pwd)"; VT="$2"; ID="$3"
HERE="$(cd "$(dirname "$0")" && pwd)"; A3="$(cd "$HERE/.." && pwd)"  # repo root
CONFIG="${CONFIG:?set CONFIG}"; TIMEOUT="${TIMEOUT:-120}"; WALL="${WALL:-600}"
case "$CONFIG" in
  baseline) ODGEN_DIR="${BASELINE_DIR:-$A3/ODGen-baseline}"; unset ODGEN_AWAIT_MODE;;
  full|settled_only|nonpromise_only|off) ODGEN_DIR="${PROTOTYPE_DIR:-$A3/ODGen}"; export ODGEN_AWAIT_MODE="$CONFIG";;
  *) echo "unknown CONFIG $CONFIG" >&2; exit 2;;
esac
ODGEN_DIR="$(cd "$ODGEN_DIR" && pwd)"
if [ "$CONFIG" = baseline ] && [ -n "$(git -C "$ODGEN_DIR" status --porcelain --untracked-files=no)" ]; then
  echo "baseline checkout $ODGEN_DIR has modified tracked files; refusing" >&2; exit 1; fi
RUN="$(date -u +%Y%m%dT%H%M%S)-$$"; RAW_ROOT="${RAW_ROOT:-$HERE/../raw/secbench}"; mkdir -p "$RAW_ROOT"; RAW_ROOT="$(cd "$RAW_ROOT" && pwd)"
OUT="$RAW_ROOT/$CONFIG/$ID/$RUN"; mkdir -p "$OUT"
cd "$ODGEN_DIR"; rm -rf logs tmp_env; . "$HERE/lib_provenance.sh"
CMD=(uv run --frozen python ./odgen.py "$PKG" --nodejs -a -q -t "$VT" --timeout "$TIMEOUT")
START=$(date +%s.%N)
timeout -k 10 "$WALL" /usr/bin/time -v -o "$OUT/time.txt" "${CMD[@]}" > "$OUT/stdout.txt" 2> "$OUT/stderr.txt"; RC=$?
END=$(date +%s.%N)
cp logs/*.log "$OUT/" 2>/dev/null || true
if grep -qE "($VT detected|Prototype pollution detected)" "$OUT/stdout.txt" && ! grep -q "$VT not detected" "$OUT/stdout.txt"; then V=DETECTED; else V=NOT_DETECTED; fi
STATUS=ok
grep -qs "timedout after" "$OUT"/*.log && STATUS=timeout
grep -qs "Traceback" "$OUT/stderr.txt" && STATUS=exception
[ "$RC" -eq 124 ] && STATUS=wall_timeout
[ "$RC" -ne 0 ] && [ "$RC" -ne 124 ] && STATUS="error_rc$RC"
RSS_KB=$(awk -F: '/Maximum resident/{gsub(/ /,"",$2);print $2}' "$OUT/time.txt" 2>/dev/null)
GRAPH=$(sed -n 's/^Graph size: \([0-9]*\),.*/\1/p' "$OUT/stdout.txt" | tail -1)
DEC=$(grep -ho "branch=[A-Za-z0-9_]*" "$OUT"/main.log 2>/dev/null | sort | uniq -c | awk '{printf "%s:%s ", substr($2,8), $1}')
cat > "$OUT/meta.txt" <<M
config=$CONFIG
pythonhashseed=${PYTHONHASHSEED:-unset}
await_mode=${ODGEN_AWAIT_MODE:-n/a (baseline code)}
case_id=$ID
package_dir=$PKG
vul_type=$VT
command=${ODGEN_AWAIT_MODE:+ODGEN_AWAIT_MODE=$ODGEN_AWAIT_MODE }${CMD[*]}
odgen_dir=$ODGEN_DIR
odgen_commit=$ODGEN_COMMIT
odgen_diff_vs_c5157ee_sha256=$ODGEN_DIFF_SHA
odgen_modified_files=$ODGEN_MODIFIED
python=$(uv run --frozen python --version 2>&1)
node=$(node --version)
host=$(uname -sm)
timeout_s=$TIMEOUT
wall_limit_s=$WALL
rc=$RC
status=$STATUS
verdict=$V
wall_s=$(python3 -c "print(round($END-$START,3))")
peak_rss_kb=$RSS_KB
graph_size=$GRAPH
await_decisions=$DEC
M
echo "$CONFIG $ID $STATUS $V wall=$(python3 -c "print(round($END-$START,2))") graph=$GRAPH dec=$DEC"
