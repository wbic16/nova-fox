#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=15
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
for i in $(seq 1 80); do
  B=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,number,duration")
  echo "poll $i $(date -Is) $B"
  echo "$B" | grep -q '"building":false' && break
  sleep 30
done
echo "=== FINAL API ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" > /tmp/demo35-ee1041c-build-api.json
head -c 2000 /tmp/demo35-ee1041c-build-api.json; echo
echo "=== CONSOLE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo35-ee1041c-console.log
wc -l /tmp/demo35-ee1041c-console.log
echo "ok_count=$(grep -c '  ok' /tmp/demo35-ee1041c-console.log || true)"
echo "FAIL_count=$(grep -c 'FAIL' /tmp/demo35-ee1041c-console.log || true)"
grep -E 'passed, .* failed' /tmp/demo35-ee1041c-console.log | tail -2
echo "--- FAIL lines verbatim ---"
grep -n 'FAIL' /tmp/demo35-ee1041c-console.log || true
echo "--- idea lines ---"
grep -n -i 'idea' /tmp/demo35-ee1041c-console.log || true
echo "--- fox-vision / portal detail lines ---"
grep -n 'cross-back\|slope stance' /tmp/demo35-ee1041c-console.log || true
echo "--- console errors ---"
grep -n -i 'console error' /tmp/demo35-ee1041c-console.log || true
echo "=== JOURNAL (jenkins restarts during run) ==="
sudo journalctl -u jenkins.service --since "25 min ago" --no-pager 2>&1 | grep -E 'Stopped|Started' | tail -10 || echo "none"
echo "=== INVARIANTS AFTER ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
