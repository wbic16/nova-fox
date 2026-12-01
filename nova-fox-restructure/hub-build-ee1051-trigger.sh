#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "token_length=${#TOKEN}"
echo "=== BEFORE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=builds[number,result,building],lastBuild[number,result,building],nextBuildNumber"
echo
echo "=== TRIGGER TREE=demo36 ==="
curl -s -D /tmp/demo36-ee1051-headers.txt -o /tmp/demo36-ee1051-trigger-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo36"
grep -i '^Location:' /tmp/demo36-ee1051-headers.txt || true
cat /tmp/demo36-ee1051-trigger-body.txt; echo
LOC=$(grep -i '^Location:' /tmp/demo36-ee1051-headers.txt | tr -d '\r' | awk '{print $2}')
for i in $(seq 1 30); do
  sleep 10
  if [ -n "$LOC" ]; then
    Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json")
    echo "queue poll $i: $Q" | head -c 1000; echo
    NUM=$(echo "$Q" | grep -o '"number":[0-9]*' | head -1 | grep -o '[0-9]*')
    if echo "$Q" | grep -q '"executable"'; then echo "BUILD_NUM=$NUM"; echo "$NUM" > /tmp/demo36-ee1051-buildnum.txt; break; fi
    echo "$Q" | grep -q '"cancelled":true' && break
  fi
done
cat /tmp/demo36-ee1051-buildnum.txt 2>/dev/null || echo "buildnum_file_missing"
