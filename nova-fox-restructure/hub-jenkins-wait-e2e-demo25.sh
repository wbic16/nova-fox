#!/bin/bash
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo25/builds/1
for i in $(seq 1 100); do
  if sudo test -f "$B/build.xml"; then
    res=$(sudo grep -o '<result>[A-Z]*</result>' "$B/build.xml" | head -n 1)
    echo "[$i] build 1 exists ($(date '+%T')), result: ${res:-<running>}"
    [ -n "$res" ] && break
  else
    echo "[$i] build 1 not started yet ($(date '+%T'))"
  fi
  sleep 30
done
echo "=== build.xml summary ==="
sudo grep -o '<result>[A-Z]*</result>\|<duration>[0-9]*</duration>' "$B/build.xml" 2>/dev/null | head
echo "=== node line ==="
sudo grep -m1 'Building' "$B/log" 2>/dev/null | cut -c1-200
echo "=== counts ==="
sudo grep -E 'passed, .* failed' "$B/log" 2>/dev/null || echo "no summary line in build log"
echo "ok lines: $(sudo grep -c '^  ok' "$B/log" 2>/dev/null)"
echo "=== FAIL lines ==="
sudo grep '^FAIL' "$B/log" 2>/dev/null | cut -c1-300 || echo "no FAIL lines"
echo "=== idea lines ==="
sudo grep -i 'idea' "$B/log" 2>/dev/null | cut -c1-200 | head -n 20 || echo "no idea lines"
echo "=== console tail ==="
sudo tail -n 8 "$B/log" 2>/dev/null | cut -c1-300
echo "=== DONE ==="
