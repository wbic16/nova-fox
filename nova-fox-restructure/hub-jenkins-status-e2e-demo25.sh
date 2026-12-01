#!/bin/bash
set -u
date '+hub time: %F %T %Z'
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo25/builds/1
echo "=== build 1 ==="
sudo ls "$B" 2>/dev/null || echo "no build 1 dir yet"
sudo grep -o '<result>[A-Z]*</result>\|<duration>[0-9]*</duration>' "$B/build.xml" 2>/dev/null | head || echo "no result yet (running or absent)"
echo "=== node + head ==="
sudo grep -m1 'Building' "$B/log" 2>/dev/null | cut -c1-200
sudo grep -m1 'CHROME_BIN' "$B/log" 2>/dev/null | cut -c1-200
echo "=== progress: ok/FAIL so far ==="
echo "ok: $(sudo grep -c '^  ok' "$B/log" 2>/dev/null)  FAIL: $(sudo grep -c '^FAIL' "$B/log" 2>/dev/null)"
sudo grep '^FAIL' "$B/log" 2>/dev/null | cut -c1-250 || true
sudo grep -E 'passed, .* failed' "$B/log" 2>/dev/null || echo "no summary yet"
echo "=== last 5 log lines ==="
sudo tail -n 5 "$B/log" 2>/dev/null | cut -c1-250
echo "=== chrome/node procs ==="
pgrep -af 'cdp_test3' | head -n 3 || echo "no cdp_test3 running"
echo "=== DONE ==="
