# Sourced by run_case.sh and run_pkg.sh with the ODGen checkout as the current directory.
# Sets ODGEN_COMMIT, ODGEN_BRANCH, ODGEN_DIFF_SHA (sha256 of the committed src/ diff vs upstream c5157ee, written with
# a/src b/src prefixes so it equals the A3 value `git diff c5157ee -- src` for the same code) and ODGEN_MODIFIED
# (uncommitted tracked changes inside this checkout). Works when ODGen is the repo root (baseline clone) or a
# subfolder (ODGen/ in this repo). A copy without .git (SecBench worker) reads .provenance written by make_workers.sh.
UPSTREAM_COMMIT=c5157ee9f560a93364708ff2276dba71d1967cc3
_sha() { if command -v sha256sum >/dev/null; then sha256sum; else shasum -a 256; fi | cut -d' ' -f1; }
if git rev-parse --git-dir >/dev/null 2>&1; then
  _P="$(git rev-parse --show-prefix)"
  ODGEN_COMMIT="$(git rev-parse HEAD)"; ODGEN_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
  ODGEN_DIFF_SHA="$(git diff --src-prefix=a/src/ --dst-prefix=b/src/ "$UPSTREAM_COMMIT:src" "HEAD:${_P}src" | _sha)"
  ODGEN_MODIFIED="$(git status --porcelain --untracked-files=no -- . | wc -l | tr -d ' ')"
elif [ -f .provenance ]; then . ./.provenance
else ODGEN_COMMIT=unknown; ODGEN_BRANCH=unknown; ODGEN_DIFF_SHA=unknown; ODGEN_MODIFIED=unknown; fi
