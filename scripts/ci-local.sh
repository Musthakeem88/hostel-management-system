#!/usr/bin/env bash
# Runs the CI checks on a local machine: backend and admin-frontend in parallel, like the
# two jobs in .github/workflows/ci.yml. Exits with an error if either one fails.
#
# Usage:  bash scripts/ci-local.sh
set -uo pipefail          # no -e: we want to collect both results ourselves

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOGS="$ROOT/.ci-logs"
mkdir -p "$LOGS"

echo "Running checks in parallel - logs in .ci-logs/"
bash "$ROOT/scripts/ci-backend.sh"        > "$LOGS/backend.log" 2>&1 &
backend_pid=$!
bash "$ROOT/scripts/ci-admin-frontend.sh" > "$LOGS/admin-frontend.log" 2>&1 &
frontend_pid=$!

wait "$backend_pid";  backend_status=$?
wait "$frontend_pid"; frontend_status=$?

result() { [ "$1" -eq 0 ] && echo "passed" || echo "FAILED (see $2)"; }
echo "Backend:        $(result $backend_status .ci-logs/backend.log)"
echo "Admin frontend: $(result $frontend_status .ci-logs/admin-frontend.log)"

if [ "$backend_status" -ne 0 ] || [ "$frontend_status" -ne 0 ]; then
  exit 1
fi
echo; echo "All local checks passed"
