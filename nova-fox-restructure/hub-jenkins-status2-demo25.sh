#!/bin/bash
set -u
sleep "${1:-0}"
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo25/builds/2
date '+hub time: %F %T %Z'
if ! sudo test -d "$B"; then echo "build 2 not started yet"; exit 0; fi
sudo grep -o '<result>[A-Z]*</result>\|<duration>[0-9]*</duration>' "$B/build.xml" 2>/dev/null | head -n 2 || true
echo "ok: $(sudo grep -c '^  ok' "$B/log" 2>/dev/null)  FAIL: $(sudo grep -c '^FAIL' "$B/log" 2>/dev/null)"
sudo grep '^FAIL' "$B/log" 2>/dev/null | cut -c1-280 || true
sudo grep -E 'passed, .* failed' "$B/log" 2>/dev/null || echo "no summary yet"
sudo tail -n 3 "$B/log" 2>/dev/null | cut -c1-250
pgrep -af 'cdp_test3' | head -n 2 || echo "no cdp_test3 running"
echo "=== DONE ==="
