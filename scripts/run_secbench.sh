#!/usr/bin/env bash
# SUPERSEDED: first attempt, killed by the VM per-call limit (output in raw/_dev/final/killed_batch_*). Use run_secbench_chunk.sh.
# Run baseline and fix on SecBench.js packages, 4 worker copies of ODGen (${WORK:-$HOME/work}/base1,base2,full1,full2), 1 run each.
# Usage: CLASSES="command-injection code-injection" nohup ./run_secbench.sh > ../raw/run_secbench-<ts>.log 2>&1 &
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; LIST="$HERE/../secbench/secbench_list.tsv"; PKG_ROOT="${PKG_ROOT:-$HOME/secbench_pkgs}"
CLASSES="${CLASSES:-command-injection code-injection}"
JOBS="$(mktemp)"
for c in $CLASSES; do awk -F'\t' -v c="$c" '$1==c{print $1"\t"$2"\t"$3}' "$LIST"; done | sort -u > "$JOBS"
split -n l/2 -d "$JOBS" "$JOBS.part"
worker() { cfg="$1"; dir="$2"; part="$3"
  while IFS=$'\t' read -r cls n v; do
    case "$cls" in command-injection) vt=os_command;; code-injection) vt=code_exec;; prototype-pollution) vt=proto_pollution;; esac
    p="$PKG_ROOT/$(echo "$n@$v" | tr '/' '+')/package"; id="$cls/$(echo "$n@$v" | tr '/' '+')"
    if [ ! -f "$p/package.json" ]; then echo "$cfg $id SKIP not_downloaded"; continue; fi
    if [ "$cfg" = baseline ]; then CONFIG=baseline BASELINE_DIR="$dir" bash "$HERE/run_pkg.sh" "$p" "$vt" "$id"
    else CONFIG=full PROTOTYPE_DIR="$dir" bash "$HERE/run_pkg.sh" "$p" "$vt" "$id"; fi
  done < "$part"; }
echo "start $(date -u +%FT%TZ) classes=$CLASSES jobs=$(wc -l < "$JOBS")"
worker baseline ${WORK:-$HOME/work}/base1 "$JOBS.part00" & worker baseline ${WORK:-$HOME/work}/base2 "$JOBS.part01" &
worker full ${WORK:-$HOME/work}/full1 "$JOBS.part00" & worker full ${WORK:-$HOME/work}/full2 "$JOBS.part01" &
wait; echo "done $(date -u +%FT%TZ)"
