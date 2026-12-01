#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "token_length=${#TOKEN}"
echo "=== BEFORE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=builds[number,result,building],lastBuild[number,result,building],nextBuildNumber"
echo
echo "=== TRIGGER TREE=demo33 ==="
curl -s -D /tmp/demo33-ee1038-headers.txt -o /tmp/demo33-ee1038-trigger-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo33"
cat /tmp/demo33-ee1038-headers.txt
cat /tmp/demo33-ee1038-trigger-body.txt; echo
echo "=== QUEUE POLL ==="
LOC=$(grep -i '^Location:' /tmp/demo33-ee1038-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
for i in $(seq 1 30); do
  sleep 10
  if [ -n "$LOC" ]; then Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json"); echo "queue poll $i: $Q" | head -c 1500; echo; echo "$Q" | grep -q '"executable"' && break; echo "$Q" | grep -q '"cancelled":true' && break; fi
  OUT=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,building,result],nextBuildNumber")
  echo "job poll $i: $OUT"
  NUM=$(echo "$OUT" | grep -o '"number":[0-9]*' | head -1 | grep -o '[0-9]*')
  if [ -n "$NUM" ] && [ "$NUM" -gt 11 ]; then echo "NEW_BUILD=$NUM"; echo "$NUM" > /tmp/demo33-ee1038-buildnum.txt; break; fi
done
cat /tmp/demo33-ee1038-buildnum.txt 2>/dev/null || echo "buildnum_file_missing"
ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ | tail -20
