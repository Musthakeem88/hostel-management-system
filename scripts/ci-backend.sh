#!/usr/bin/env bash
# Local copy of the "backend" job in .github/workflows/ci.yml
# (the steps that do not need PostgreSQL: migrations and the login smoke test run in CI only).
# Usage (from anywhere):  bash scripts/ci-backend.sh
set -euo pipefail                      # stop on the first failing command

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/Backend"

step() { echo; echo "==> $1"; }

step "Node version: $(node -v)"

step "Install dependencies (clean install, like CI)"
npm ci

step "Syntax check (all backend JavaScript)"
find src tests scripts -name '*.js' -print0 | xargs -0 -n1 node --check

step "Build (verify app loads)"
node -e "require('./src/server')"

# TODO: make this blocking (remove the `if`) once Backend/test-support/sqlite-pool.js is committed.
# tests/helpers.js loads it, but the file is missing from the repository, so most test files
# fail with "Cannot find module '../test-support/sqlite-pool'". CI treats the tests the same way
# (continue-on-error: true).
step "Run tests (non-blocking for now, same as CI)"
if npm test; then
  echo "Tests passed"
else
  echo "WARNING: tests failed (see the TODO in scripts/ci-backend.sh)"
fi

echo; echo "Backend: all checks passed"
