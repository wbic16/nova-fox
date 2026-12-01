#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=24
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
[ -n "$TOKEN" ] || { echo "TOKEN_EMPTY"; exit 2; }
for i in $(seq 1 50); do
  J=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=number,result,building,duration,estimatedDuration")
  echo "poll $i EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )): $J"
  echo "$J" | grep -q '"building":false' && break
  sleep 10
done
J=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=number,result,building,duration")
echo "FINAL: $J"
if echo "$J" | grep -q '"building":false'; then
  echo "=== CONSOLE (tail) ==="
  curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo41-console.txt
  wc -l /tmp/demo41-console.txt
  grep -E 'passed|failed' /tmp/demo41-console.txt | tail -5
  echo "roadmap_lines:"; grep 'roadmap:' /tmp/demo41-console.txt
  echo "form_ok=$(grep -c 'ok  form:' /tmp/demo41-console.txt || true) form_fail=$(grep -c 'FAIL  form:' /tmp/demo41-console.txt || true)"
  echo "idea_ok=$(grep -c 'ok  idea door:' /tmp/demo41-console.txt || true) idea_fail=$(grep -c 'FAIL  idea door:' /tmp/demo41-console.txt || true)"
  echo "FAIL_lines:"; grep 'FAIL' /tmp/demo41-console.txt | head -30
  tail -25 /tmp/demo41-console.txt
fi
