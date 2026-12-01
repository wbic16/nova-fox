#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=$(cat /tmp/demo35-ee1048-buildnum.txt 2>/dev/null)
if [ -z "$BN" ]; then echo "NO_BUILDNUM"; exit 2; fi
echo "polling build $BN"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
for i in $(seq 1 80); do
  B=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,number,duration,estimatedDuration")
  echo "poll $i $(date -Is) $B"
  echo "$B" | grep -q '"building":false' && break
  sleep 30
done
echo "=== FINAL API ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" > /tmp/demo35-ee1048-build-api.json
cat /tmp/demo35-ee1048-build-api.json | head -c 3000; echo
echo "=== CONSOLE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo35-ee1048-console.log
wc -l /tmp/demo35-ee1048-console.log; wc -c /tmp/demo35-ee1048-console.log
tail -120 /tmp/demo35-ee1048-console.log
echo "=== COUNTS ==="
grep -E 'passed|failed' /tmp/demo35-ee1048-console.log | tail -20
echo "--- FAIL lines verbatim ---"; grep -n 'FAIL' /tmp/demo35-ee1048-console.log || true
echo "--- idea lines ---"; grep -n -i 'idea' /tmp/demo35-ee1048-console.log || true
echo "--- console errors ---"; grep -n -i 'console error' /tmp/demo35-ee1048-console.log || true
echo "=== INVARIANTS AFTER ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; git status --porcelain -- builds/demo35 builds/demo20 builds/demo33 builds/demo21; echo "(end)"
sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo35/game3.js | head; grep -n '9415' builds/demo35/cdp_test3.mjs | head -3
echo "LOG_PATHS /tmp/demo35-ee1048-console.log /tmp/demo35-ee1048-build-api.json /tmp/demo35-ee1048-unit.log build=$BN"
