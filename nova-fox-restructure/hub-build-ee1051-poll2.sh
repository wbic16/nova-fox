#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=18
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
for i in $(seq 1 90); do
  B=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,number,duration")
  echo "poll $i $(date -Is) $B"
  echo "$B" | grep -q '"building":false' && break
  sleep 30
done
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" > /tmp/demo36-ee1051b-build-api.json
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo36-ee1051b-console.log
echo "=== RESULT ==="
grep -E 'passed, .* failed' /tmp/demo36-ee1051b-console.log | tail -2
grep -n 'FAIL' /tmp/demo36-ee1051b-console.log || echo "NO FAIL LINES"
grep -n 'console:' /tmp/demo36-ee1051b-console.log | tail -30
grep -n 'slope stance' /tmp/demo36-ee1051b-console.log || true
echo "idea_ok=$(grep -c 'ok  idea door' /tmp/demo36-ee1051b-console.log)"
grep -n -i 'console error' /tmp/demo36-ee1051b-console.log || true
grep -E '"result"|"duration"' /tmp/demo36-ee1051b-build-api.json | head -2
