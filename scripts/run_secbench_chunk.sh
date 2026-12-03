#!/usr/bin/env bash
# Resumable SecBench.js runner for a shell with a per-call time limit (Cowork VM: 180 s per call).
# Each call starts pending jobs on 4 workers until START_UNTIL seconds have passed, then waits for them.
# A job is done when $RAW_ROOT/<config>/<id>/*/meta.txt exists; interrupted runs (no meta.txt) are kept and redone.
# Both configs run with the same PYTHONHASHSEED (ODGen's package mode explores in hash order; see notes).
# Workers: scripts/make_workers.sh creates $WORK/base1..4 and $WORK/full1..4 (default WORK=~/work) first.
# Usage: SEED=0 CLASSES="command-injection code-injection" TIMEOUT=60 WALL=75 START_UNTIL=95 ./run_secbench_chunk.sh
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; LIST="$HERE/../secbench/secbench_list.tsv"; PKG_ROOT="${PKG_ROOT:-$HOME/secbench_pkgs}"
CLASSES="${CLASSES:-command-injection code-injection}"; SEED="${SEED:-0}"; START_UNTIL="${START_UNTIL:-95}"
export TIMEOUT="${TIMEOUT:-60}" WALL="${WALL:-75}" PYTHONHASHSEED="$SEED"
export RAW_ROOT="$(cd "$HERE/.." && pwd)/raw/secbench/seed$SEED"; mkdir -p "$RAW_ROOT"
T0=$(date +%s); PEND="$(mktemp)"
for c in $CLASSES; do awk -F'\t' -v c="$c" '$1==c{print $1"\t"$2"\t"$3}' "$LIST"; done | sort -u | \
while IFS=$'\t' read -r cls n v; do id="$cls/$(echo "$n@$v" | tr '/' '+')"
  for cfg in baseline full; do ls "$RAW_ROOT/$cfg/$id"/*/meta.txt >/dev/null 2>&1 || printf '%s\t%s\t%s\t%s\n' "$cfg" "$cls" "$n" "$v"; done
done > "$PEND"
echo "pending=$(wc -l < "$PEND") seed=$SEED"
worker() { k="$1"; i=0
  while IFS=$'\t' read -r cfg cls n v; do i=$((i+1)); [ $(( (i-1) % 4 + 1 )) -eq "$k" ] || continue
    [ $(( $(date +%s) - T0 )) -lt "$START_UNTIL" ] || break
    case "$cls" in command-injection) vt=os_command;; code-injection) vt=code_exec;; prototype-pollution) vt=proto_pollution;; esac
    p="$PKG_ROOT/$(echo "$n@$v" | tr '/' '+')/package"; id="$cls/$(echo "$n@$v" | tr '/' '+')"
    if [ ! -f "$p/package.json" ]; then mkdir -p "$RAW_ROOT/$cfg/$id/not_downloaded"; printf 'status=not_downloaded\nverdict=NA\nconfig=%s\ncase_id=%s\n' "$cfg" "$id" > "$RAW_ROOT/$cfg/$id/not_downloaded/meta.txt"; echo "$cfg $id SKIP not_downloaded"; continue; fi
    if [ "$cfg" = baseline ]; then CONFIG=baseline BASELINE_DIR="${WORK:-$HOME/work}/base$k" bash "$HERE/run_pkg.sh" "$p" "$vt" "$id"
    else CONFIG=full PROTOTYPE_DIR="${WORK:-$HOME/work}/full$k" bash "$HERE/run_pkg.sh" "$p" "$vt" "$id"; fi
  done < "$PEND"; }
for k in 1 2 3 4; do worker $k & done; wait
echo "remaining=$(( $(wc -l < "$PEND") )) (before this call) elapsed=$(( $(date +%s) - T0 ))s"
