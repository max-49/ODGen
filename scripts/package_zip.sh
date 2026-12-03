#!/usr/bin/env bash
# Build A3_<studentID>.zip next to submission/, excluding the TODO list and OS junk.
# Usage: ./package_zip.sh <studentID>
set -euo pipefail
# A3 only (built the A3 ZIP from the old submission/ layout); kept for the record.
ID="${1:?usage: package_zip.sh <studentID>}"; HERE="$(cd "$(dirname "$0")" && pwd)"; SUB="$(cd "$HERE/.." && pwd)"
[ -f "$SUB/report.pdf" ] || { echo "missing report.pdf" >&2; exit 1; }
cd "$SUB/.."; rm -f "A3_$ID.zip"
zip -rq "A3_$ID.zip" "$(basename "$SUB")" -x "*/SUBMISSION_TODO.md" "*/raw/_dev/*/babel_env/node_modules/*" "*.DS_Store" "*/__pycache__/*"
echo "wrote $(pwd)/A3_$ID.zip"; unzip -l "A3_$ID.zip" | tail -1
