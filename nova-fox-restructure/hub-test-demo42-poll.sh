#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=$(cat /tmp/demo42-test-buildnum.txt 2>/dev/null)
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
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" > /tmp/demo42-test-build-api.json
cat /tmp/demo42-test-build-api.json | head -c 3000; echo
echo "=== CONSOLE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo42-test-e2e-console.log
wc -l /tmp/demo42-test-e2e-console.log; wc -c /tmp/demo42-test-e2e-console.log
tail -200 /tmp/demo42-test-e2e-console.log
echo "=== COUNTS ==="
grep -E 'passed|failed' /tmp/demo42-test-e2e-console.log | tail -20
echo "--- FAIL lines verbatim ---"; grep -n 'FAIL' /tmp/demo42-test-e2e-console.log || true
echo "--- sections ---"; grep -n '===\|SECTION\|section' /tmp/demo42-test-e2e-console.log | head -80 || true
echo "--- roadmap lines ---"; grep -n 'roadmap' /tmp/demo42-test-e2e-console.log || true
echo "--- form lines ---"; grep -n 'form' /tmp/demo42-test-e2e-console.log || true
echo "--- idea lines ---"; grep -n 'idea' /tmp/demo42-test-e2e-console.log || true
echo "--- console errors ---"; grep -n -i 'console error' /tmp/demo42-test-e2e-console.log || true; echo "console_error_count=$(grep -c -i 'console error' /tmp/demo42-test-e2e-console.log || true)"
echo "=== INVARIANTS AFTER ==="
cd /home/wbic16/nf-repo; git rev-parse HEAD; git rev-parse origin/exo; git status --porcelain -- builds/demo42 builds/demo41 builds/demo39 builds/demo21; echo "(end)"
sha256sum builds/demo42/index.html; stat -c '%s' builds/demo42/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo42/index.html | sort | uniq -c; sha256sum builds/demo42/forms.js
grep -n '9455' builds/demo42/cdp_test3.mjs | head -3
echo "LOG_PATHS hub:/tmp/demo42-test-e2e-console.log hub:/tmp/demo42-test-build-api.json hub:/tmp/demo42-test-unit.log build=$BN"
