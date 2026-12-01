#!/bin/bash
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds/1
for i in $(seq 1 80); do
  if sudo test -f "$B/build.xml"; then
    res=$(sudo grep -o '<result>[A-Z]*</result>' "$B/build.xml" | head -n 1)
    echo "[$i] build 1 exists, result so far: ${res:-<running>}"
    [ -n "$res" ] && break
  else
    echo "[$i] build 1 not started yet ($(date '+%T'))"
  fi
  sleep 30
done
echo "=== build.xml summary ==="
sudo grep -o '<result>[A-Z]*</result>\|<duration>[0-9]*</duration>\|<timestamp>[0-9]*</timestamp>' "$B/build.xml" 2>/dev/null | head
echo "=== console tail ==="
sudo tail -n 30 "$B/log" 2>/dev/null | cut -c1-300
echo "=== counts ==="
sudo grep -E 'passed, .* failed' "$B/log" 2>/dev/null || echo "no summary line in build log"
echo "FAIL lines: $(sudo grep -c '^FAIL' "$B/log" 2>/dev/null)"
echo "ok lines: $(sudo grep -c '^  ok' "$B/log" 2>/dev/null)"
echo "=== DONE ==="
