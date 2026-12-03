#!/usr/bin/env bash
# Download the vulnerable package versions listed in secbench/secbench_list.tsv (class, name, version, sink, secbench dir)
# from the npm registry into $PKG_ROOT (default ~/secbench_pkgs). SecBench.js commit 5d362353550a8baa42bba34edd26e5fb86d41b60.
# Usage: CLASSES="command-injection code-injection" ./fetch_secbench.sh
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; LIST="$HERE/../secbench/secbench_list.tsv"
PKG_ROOT="${PKG_ROOT:-$HOME/secbench_pkgs}"; mkdir -p "$PKG_ROOT"
CLASSES="${CLASSES:-command-injection code-injection prototype-pollution}"
fetch() { n="$1"; v="$2"; d="$PKG_ROOT/$(echo "$n@$v" | tr '/' '+')"
  [ -f "$d/package/package.json" ] && return 0
  mkdir -p "$d" && cd "$d" && t=$(npm pack "$n@$v" --silent 2>/dev/null | tail -1) && [ -n "$t" ] && tar xzf "$t" && rm -f "$t" || echo "FAIL $n@$v"; }
export -f fetch; export PKG_ROOT
for c in $CLASSES; do awk -F'\t' -v c="$c" '$1==c{print $2"\t"$3}' "$LIST"; done | sort -u | \
  while IFS=$'\t' read -r n v; do echo "$n $v"; done | xargs -P 8 -n 2 bash -c 'fetch "$0" "$1"'
