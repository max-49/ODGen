#!/usr/bin/env bash
# Create 4 baseline + 4 fix worker copies for run_secbench_chunk.sh (each run deletes logs/ and tmp_env/ in its
# ODGen directory, so parallel workers need separate copies). Run scripts/setup_a3.sh first.
# Usage: [WORK=~/work] ./make_workers.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/.." && pwd)"; WORK="${WORK:-$HOME/work}"; mkdir -p "$WORK"
for k in 1 2 3 4; do
  [ -d "$WORK/base$k" ] || cp -a "$ROOT/ODGen-baseline" "$WORK/base$k"
  if [ ! -d "$WORK/full$k" ]; then cp -a "$ROOT/ODGen" "$WORK/full$k"
    (cd "$ROOT/ODGen" && . "$HERE/lib_provenance.sh" && printf 'ODGEN_COMMIT=%s\nODGEN_BRANCH=%s\nODGEN_DIFF_SHA=%s\nODGEN_MODIFIED=%s\n' \
      "$ODGEN_COMMIT" "$ODGEN_BRANCH" "$ODGEN_DIFF_SHA" "$ODGEN_MODIFIED") > "$WORK/full$k/.provenance"; fi
done; echo "workers in $WORK"
