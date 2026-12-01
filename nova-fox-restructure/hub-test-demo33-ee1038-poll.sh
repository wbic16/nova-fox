#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=$(cat /tmp/demo33-ee1038-buildnum.txt 2>/dev/null)
if [ -z "$BN" ]; then echo "NO_BUILDNUM"; exit 2; fi
echo "polling build $BN"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
for i in $(seq 1 60); do
  B=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,number,duration,estimatedDuration")
  echo "poll $i $(date -Is) $B"
  echo "$B" | grep -q '"building":false' && break
  sleep 30
done
echo "=== FINAL API ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" > /tmp/demo33-ee1038-build-api.json
cat /tmp/demo33-ee1038-build-api.json | head -c 4000; echo
echo "=== CONSOLE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo33-ee1038-console.log
wc -l /tmp/demo33-ee1038-console.log; wc -c /tmp/demo33-ee1038-console.log
tail -150 /tmp/demo33-ee1038-console.log
echo "=== COUNTS ==="
grep -E 'passed|failed|Passed|Failed|RESULT|SUCCESS|FAILURE' /tmp/demo33-ee1038-console.log | tail -30
echo "ok_count=$(grep -c '  ok' /tmp/demo33-ee1038-console.log || true)"
echo "FAIL_count=$(grep -c 'FAIL' /tmp/demo33-ee1038-console.log || true)"
echo "--- FAIL lines verbatim ---"
grep -n 'FAIL' /tmp/demo33-ee1038-console.log || true
echo "--- idea lines ---"
grep -n -i 'idea' /tmp/demo33-ee1038-console.log || true
echo "--- console error ---"
grep -n -i 'console error\|console-error\|page error\|pageerror' /tmp/demo33-ee1038-console.log || true
echo "console_error_count=$(grep -c -i 'console error' /tmp/demo33-ee1038-console.log || true)"
echo "=== JOURNAL ==="
sudo journalctl -u jenkins.service --since "30 min ago" --no-pager 2>&1 | grep -E 'Stopped|Started|Stopping|Starting' | tail -20 || echo "no journal stop/start lines"
systemctl show jenkins -p ActiveEnterTimestamp --value
echo "=== INVARIANTS AFTER ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; git status --porcelain -- builds/demo33; sha256sum builds/demo33/index.html; stat -c '%s' builds/demo33/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo33/index.html | sort | uniq -c; grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo33/game3.js | head; grep -n '9407' builds/demo33/cdp_test3.mjs | head
echo "LOG_PATHS /tmp/demo33-ee1038-console.log /tmp/demo33-ee1038-build-api.json /tmp/demo33-ee1038-unit.log build=$BN"
