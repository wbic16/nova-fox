#!/bin/bash
set -u
N="${1:-4}"
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/$N
echo "=== result/duration ==="; sudo grep -o '<result>[A-Z]*</result>\|<duration>[0-9]*</duration>' "$B/build.xml" | head -n 4
echo "=== summary ==="; sudo grep -E 'passed, .* failed' "$B/log"
echo "ok: $(sudo grep -c '^  ok' "$B/log")  FAIL: $(sudo grep -c '^FAIL' "$B/log")"
echo "=== ALL FAIL lines FULL ==="; sudo grep '^FAIL' "$B/log"
echo "=== idea ok count ==="; sudo grep -c '^  ok  idea door:' "$B/log"; sudo grep '^  ok  idea door:' "$B/log"
echo "=== idea FAIL count ==="; sudo grep '^FAIL' "$B/log" | grep -ci 'idea' || echo 0
echo "=== console error line ==="; sudo grep -E 'no page console errors|console errors' "$B/log" || echo "none"
echo "=== chrome ==="; sudo grep -m2 -E 'CHROME_BIN|Chrome for Testing|Chromium' "$B/log"
echo "=== head lines ==="; sudo head -n 12 "$B/log"
echo "=== DONE ==="
