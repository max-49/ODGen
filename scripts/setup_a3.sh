#!/usr/bin/env bash
# Setup for this repository: two ODGen checkouts built from the same lockfiles.
#   ODGen-baseline/ : pristine Song-Li/ODGen @ c5157ee (cloned here, never modified; git-ignored)
#   ODGen/          : the modified ODGen tracked in this repository (c5157ee + patches/a3-await-sync.patch)
# Needs: git, uv, node + npm (>=18). uv downloads Python 3.11 itself.
# Usage: scripts/setup_a3.sh            (both)      scripts/setup_a3.sh baseline|prototype   (one)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; SUB="$(cd "$HERE/.." && pwd)"; ENV="$SUB/environment"
ROOT="$SUB"
UPSTREAM=https://github.com/Song-Li/ODGen.git
COMMIT=c5157ee9f560a93364708ff2276dba71d1967cc3
PATCH="$SUB/patches/a3-await-sync.patch"
WHICH="${1:-both}"

prep_env() {  # $1 = checkout dir
  cd "$1"
  cp "$ENV/pyproject.toml" "$ENV/uv.lock" "$ENV/.python-version" .
  uv sync --frozen
  cp "$ENV/node/esprima/package-lock.json" src/esprima/package-lock.json
  (cd src/esprima && npm ci --no-audit --no-fund --silent)
  cp "$ENV/node/package.json" "$ENV/node/package-lock.json" .
  npm ci --no-audit --no-fund --silent
  echo "[$1] authors' tests:"; uv run --frozen python ./odgen_test.py 2>&1 | grep -E "^Ran|^OK|FAILED" || true
}

if [ "$WHICH" = both ] || [ "$WHICH" = baseline ]; then
  B="$ROOT/ODGen-baseline"
  [ -d "$B/.git" ] || git clone -q "$UPSTREAM" "$B"
  git -C "$B" checkout -q --detach "$COMMIT"
  prep_env "$B"
fi

if [ "$WHICH" = both ] || [ "$WHICH" = prototype ]; then
  P="$ROOT/ODGen"
  [ -f "$P/odgen.py" ] || { echo "missing $P (the modified ODGen is part of this repository)" >&2; exit 1; }
  prep_env "$P"
fi
echo "Setup done. Baseline: $ROOT/ODGen-baseline   Prototype: $ROOT/ODGen"
