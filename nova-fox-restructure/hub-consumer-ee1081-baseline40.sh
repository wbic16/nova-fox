#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
[ -n "$TOKEN" ] || { echo "TOKEN_EMPTY"; exit 2; }
echo "=== TRIGGER baseline TREE=demo40 ==="
curl -s -D /tmp/demo40b-headers.txt -o /tmp/demo40b-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo40"
LOC=$(grep -i '^Location:' /tmp/demo40b-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
BN=""
for i in $(seq 1 40); do
  sleep 10
  Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json")
  if echo "$Q" | grep -q '"executable"'; then BN=$(echo "$Q" | grep -o '"number":[0-9]*' | tail -1 | grep -o '[0-9]*'); echo "BUILDNUM=$BN"; break; fi
  echo "$Q" | grep -q '"cancelled":true' && { echo "QUEUE_CANCELLED"; break; }
done
[ -n "$BN" ] || { echo "no buildnum"; exit 3; }
echo "$BN" > /tmp/demo40-baseline-buildnum.txt
for i in $(seq 1 110); do
  J=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=number,result,building,duration")
  echo "poll $i EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )): $J"
  echo "$J" | grep -q '"building":false' && break
  sleep 10
done
echo "=== CONSOLE baseline ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo40-baseline-console.txt
wc -l /tmp/demo40-baseline-console.txt
head -6 /tmp/demo40-baseline-console.txt
grep -E 'passed, [0-9]+ failed|passed.*failed' /tmp/demo40-baseline-console.txt | tail -3
echo "FAIL_lines:"; grep 'FAIL' /tmp/demo40-baseline-console.txt | head -30
echo "roadmap_lines:"; grep 'roadmap:' /tmp/demo40-baseline-console.txt || echo "none"
