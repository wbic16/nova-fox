#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
for i in $(seq 1 40); do
  B=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/6/api/json?tree=building,result,number,duration,estimatedDuration")
  echo "poll $i $(date -Is) $B"
  echo "$B" | grep -q '"building":false' && break
  sleep 60
done
echo "=== FINAL API ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/6/api/json" | head -c 4000; echo
echo "=== CONSOLE TAIL ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/6/consoleText" > /tmp/demo27-build6-console.log
wc -l /tmp/demo27-build6-console.log; tail -120 /tmp/demo27-build6-console.log
echo "=== COUNTS ==="
grep -E 'passed|failed' /tmp/demo27-build6-console.log | tail -10
echo "ok_count=$(grep -c '  ok' /tmp/demo27-build6-console.log || true)"
echo "fail_count=$(grep -c 'FAIL' /tmp/demo27-build6-console.log || true)"
echo "--- FAIL lines ---"
grep -n 'FAIL' /tmp/demo27-build6-console.log || true
echo "--- idea lines ---"
grep -n -i 'idea' /tmp/demo27-build6-console.log || true
echo "--- console error lines ---"
grep -n -i 'console error\|console-error\|page error' /tmp/demo27-build6-console.log || true
echo "=== JENKINS JOURNAL stops during run ==="
sudo journalctl -u jenkins.service --since "2026-11-26 23:44:00" --no-pager | grep -E 'Stopped|Started|Stopping|Starting' | tail -20
echo "=== INVARIANTS AFTER ==="
cd ~/nf-repo; git rev-parse HEAD; git status --porcelain -- builds/demo20 builds/demo21 builds/demo23 builds/demo25 builds/demo27; sha256sum builds/demo27/index.html; stat -c '%s' builds/demo27/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo27/index.html; grep -n 'gravityCoord:\|formCoord:\|ideaCoord:' builds/demo27/game3.js
