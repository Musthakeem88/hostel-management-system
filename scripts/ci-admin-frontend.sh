#!/usr/bin/env bash
# Local copy of the "admin-frontend" job in .github/workflows/ci.yml.
# The frontend is plain HTML/CSS/JS (no npm, no build), so the checks are:
#   1. every JavaScript file parses
#   2. every script and stylesheet that index.html loads exists
# Usage (from anywhere):  bash scripts/ci-admin-frontend.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/Admin-frontend"

step() { echo; echo "==> $1"; }

step "Node version: $(node -v)"

step "Syntax check (all frontend JavaScript)"
find . -name '*.js' -not -path '*/node_modules/*' -print0 | xargs -0 -n1 node --check

step "Check files referenced by index.html"
missing=0
for ref in $(grep -oE '(src|href)="/[^"]+\.(js|css)"' index.html | sed -E 's/^(src|href)="\/(.*)"$/\2/'); do
  if [ ! -f "$ref" ]; then
    echo "MISSING: $ref"
    missing=1
  fi
done
[ "$missing" -eq 0 ] || { echo "index.html references files that do not exist"; exit 1; }
echo "All files referenced by index.html exist"

echo; echo "Admin frontend: all checks passed"
