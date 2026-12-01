#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "token_length=${#TOKEN}"
echo "=== BEFORE builds ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=builds[number,result,building]" | head -c 2000; echo
echo "=== TRIGGER ==="
curl -s -i -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/build" -o /tmp/demo27-trigger-headers.txt -w "trigger_http=%{http_code}\n" 
cat /tmp/demo27-trigger-headers.txt
echo "=== QUEUE / wait for new build ==="
# poll for build number >5
for i in $(seq 1 30); do
  sleep 10
  OUT=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,building,result],builds[number,building,result]")
  echo "poll $i: $OUT" | head -c 2000; echo
  NUM=$(echo "$OUT" | grep -o '"lastBuild":{"building":[a-z]*,"number":[0-9]*' | grep -o '[0-9]*$')
  if [ -n "$NUM" ] && [ "$NUM" -gt 5 ]; then echo "NEW_BUILD=$NUM"; break; fi
  # also check queue location if present
  grep -i '^Location:' /tmp/demo27-trigger-headers.txt || true
done
echo "NEW_BUILD_FINAL=${NUM:-unknown}"
echo "$NUM" > /tmp/demo27-new-build.txt
