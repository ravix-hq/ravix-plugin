#!/usr/bin/env bash
# Validates that every tracked JSON file parses. Run from the repo root.
set -u
fail=0
for f in $(git ls-files '*.json'); do
  python3 -m json.tool "$f" >/dev/null || { echo "FAIL: invalid JSON $f"; fail=1; }
done
[ $fail = 0 ] && echo "OK"
exit $fail
