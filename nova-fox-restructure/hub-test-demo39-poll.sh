#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=$(cat /tmp/demo39-test-buildnum.txt 2>/dev/null)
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
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" > /tmp/demo39-test-build-api.json
cat /tmp/demo39-test-build-api.json | head -c 3000; echo
echo "=== CONSOLE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo39-test-e2e-console.log
wc -l /tmp/demo39-test-e2e-console.log; wc -c /tmp/demo39-test-e2e-console.log
tail -150 /tmp/demo39-test-e2e-console.log
echo "=== COUNTS ==="
grep -E 'passed|failed' /tmp/demo39-test-e2e-console.log | tail -20
echo "--- FAIL lines verbatim ---"; grep -n 'FAIL' /tmp/demo39-test-e2e-console.log || true
echo "--- roadmap lines ---"; grep -n 'roadmap:' /tmp/demo39-test-e2e-console.log || true
echo "--- form lines ---"; grep -n 'form:' /tmp/demo39-test-e2e-console.log || true
echo "--- idea lines ---"; grep -n 'idea' /tmp/demo39-test-e2e-console.log || true
echo "--- console errors ---"; grep -n -i 'console error' /tmp/demo39-test-e2e-console.log || true; grep -c -i 'console error' /tmp/demo39-test-e2e-console.log || true
echo "=== INVARIANTS AFTER ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; git rev-parse origin/exo; git status --porcelain -- builds/demo39 builds/demo38 builds/demo36 builds/demo21; echo "(end)"
sha256sum builds/demo39/index.html; stat -c '%s' builds/demo39/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo39/index.html | sort | uniq -c
grep -n '9439' builds/demo39/cdp_test3.mjs | head -3
echo "LOG_PATHS /tmp/demo39-test-e2e-console.log /tmp/demo39-test-build-api.json /tmp/demo39-test-unit.log build=$BN"
