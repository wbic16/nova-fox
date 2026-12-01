#!/bin/bash
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo25/builds/2
echo "=== result/duration ==="
sudo grep -o '<result>[A-Z]*</result>\|<duration>[0-9]*</duration>' "$B/build.xml" | head -n 2
echo "=== summary ==="
sudo grep -E 'passed, .* failed' "$B/log"
echo "ok: $(sudo grep -c '^  ok' "$B/log")  FAIL: $(sudo grep -c '^FAIL' "$B/log")"
echo "=== ALL FAIL lines ==="
sudo grep '^FAIL' "$B/log" | cut -c1-320
echo "=== ALL idea lines ==="
sudo grep -i 'idea' "$B/log" | cut -c1-320
echo "=== console errors check ==="
sudo grep -E 'no page console errors|harness error' "$B/log" | cut -c1-300 || echo "neither line found"
echo "=== veer + crossing ok lines ==="
sudo grep -E 'veer|keys still|standing door|same door|one link|uphill|slope door' "$B/log" | cut -c1-320
echo "=== DONE ==="
