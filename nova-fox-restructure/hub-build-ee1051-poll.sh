#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=17
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
for i in $(seq 1 90); do
  B=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,number,duration")
  echo "poll $i $(date -Is) $B"
  echo "$B" | grep -q '"building":false' && break
  sleep 30
done
echo "=== FINAL API ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" > /tmp/demo36-ee1051-build-api.json
head -c 1500 /tmp/demo36-ee1051-build-api.json; echo
echo "=== CONSOLE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo36-ee1051-console.log
wc -l /tmp/demo36-ee1051-console.log
grep -E 'passed, .* failed' /tmp/demo36-ee1051-console.log | tail -2
echo "--- FAIL lines verbatim ---"
grep -n 'FAIL' /tmp/demo36-ee1051-console.log || true
echo "--- console probe lines ---"
grep -n 'console:' /tmp/demo36-ee1051-console.log || true
echo "--- slope stance lines ---"
grep -n 'slope stance' /tmp/demo36-ee1051-console.log || true
echo "--- idea lines ---"
grep -n -i 'idea door' /tmp/demo36-ee1051-console.log || true
echo "--- console errors ---"
grep -n -i 'console error' /tmp/demo36-ee1051-console.log || true
echo "=== JENKINS RESTARTS DURING RUN ==="
sudo journalctl -u jenkins.service --since "30 min ago" --no-pager 2>&1 | grep -E 'Stopped|Started' | tail -5 || echo "none"
