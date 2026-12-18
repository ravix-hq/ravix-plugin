#!/usr/bin/env bash
# Validates manifests and checks the handoff guidance. Run from the repo root.
set -u
fail=0
check() { if ! grep -qiE -- "$2" "$1"; then echo "FAIL: $1 missing /$2/"; fail=1; fi; }
for f in $(git ls-files '*.json'); do python3 -m json.tool "$f" >/dev/null || { echo "FAIL: invalid JSON $f"; fail=1; }; done
h=skills/ravix-handoff/SKILL.md
for p in 'new task' 'handoff' 'monitor' 'only the Ravix MCP' 'do not use the Ravix web UI' 'give the task `url` and stop' \
  'No polling' 'rejected' 'user decisions vs\. agent suggestions' 'verified facts vs\.' 'stopping point' 'authorized next steps' \
  'Do not invent' 'try the other option' 'wait for the user' 'Do not paste secrets' 'agent_not_connected' 'same `request_id`'; do check $h "$p"; done
check skills/ravix/SKILL.md 'Pick the intent first'
check skills/ravix/SKILL.md 'do \*\*not\*\* apply'
check POWER.md 'Handoff'
check POWER.md 'return the task URL and stop'
! grep -q 'Do not wait on the task unless' $h || { echo "FAIL: stale wait text"; fail=1; }
[ $fail = 0 ] && echo "OK"
exit $fail
