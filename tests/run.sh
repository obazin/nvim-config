#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
audit_test_dir=$(mktemp -d)
trap 'rm -rf "$audit_test_dir"' EXIT
export XDG_STATE_HOME="$audit_test_dir/state"
export XDG_CACHE_HOME="$audit_test_dir/cache"
export NVIM_LOG_FILE="$audit_test_dir/nvim.log"
if [ "$#" -eq 0 ]; then
  set -- tests/*_test.lua
fi
# Run every file even after a failure, so one run reports all of them.
failures=0
for test_file in "$@"; do
  if ! nvim --headless -u NONE -i NONE -l tests/run.lua "$test_file"; then
    echo "FAIL $test_file" >&2
    failures=$((failures + 1))
  fi
done
if [ "$failures" -gt 0 ]; then
  echo "$failures test file(s) failed" >&2
  exit 1
fi
