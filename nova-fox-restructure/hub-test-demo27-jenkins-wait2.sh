#!/bin/bash
set -u
N="${1:-5}"
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/$N
for i in $(seq 1 110); do
  if sudo test -f "$B/log"; then
    res=$(sudo grep -o '<result>[A-Z]*</result>' "$B/build.xml" 2>/dev/null | head -n 1)
    fin=$(sudo grep -c "^Finished:" "$B/log" 2>/dev/null || true); fin=${fin:-0}
    okc=$(sudo grep -c '^  ok' "$B/log" 2>/dev/null || echo 0); fc=$(sudo grep -c '^FAIL' "$B/log" 2>/dev/null || echo 0)
    echo "[$i] build $N log exists ($(date '+%T')) result: ${res:-<none>} finished_lines=$fin ok=$okc FAIL=$fc"
    if [ -n "$res" ] || [ "${fin:-0}" != "0" ]; then break; fi
  else echo "[$i] build $N not started yet ($(date '+%T'))"; fi
  sleep 30
done
echo "=== FINAL build $N ==="
sudo grep -o '<result>[A-Z]*</result>\|<duration>[0-9]*</duration>' "$B/build.xml" 2>/dev/null | head || echo "no build.xml result"
sudo grep '^Finished:' "$B/log" 2>/dev/null || echo "no Finished line"
sudo grep -m1 'Building' "$B/log" 2>/dev/null | cut -c1-250 || true
sudo grep -m1 'CHROME_BIN' "$B/log" 2>/dev/null | cut -c1-250 || true
echo "=== summary ==="; sudo grep -E 'passed, .* failed' "$B/log" 2>/dev/null || echo "no summary line"
echo "ok: $(sudo grep -c '^  ok' "$B/log" 2>/dev/null)  FAIL: $(sudo grep -c '^FAIL' "$B/log" 2>/dev/null)"
echo "=== ALL FAIL lines ==="; sudo grep '^FAIL' "$B/log" 2>/dev/null | cut -c1-600 || echo "no FAIL lines"
echo "=== ALL idea lines ==="; sudo grep -i 'idea' "$B/log" 2>/dev/null | cut -c1-600 || echo "no idea lines"
echo "=== console lines ==="; sudo grep -iE 'console error|no page console|harness error' "$B/log" 2>/dev/null | cut -c1-600 || echo "no console summary lines"
echo "=== tail ==="; sudo tail -n 12 "$B/log" 2>/dev/null | cut -c1-600
echo "=== log path ==="; echo "$B/log"; sudo ls -l "$B/log" "$B/build.xml" 2>/dev/null
echo "=== DONE ==="
