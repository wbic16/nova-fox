#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "token_length=${#TOKEN}"
echo "=== BEFORE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=builds[number,result,building],lastBuild[number,result,building],nextBuildNumber"; echo
echo "=== TRIGGER TREE=demo35 ==="
curl -s -D /tmp/demo35-ee1048-headers.txt -o /tmp/demo35-ee1048-trigger-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo35"
cat /tmp/demo35-ee1048-headers.txt; cat /tmp/demo35-ee1048-trigger-body.txt; echo
LOC=$(grep -i '^Location:' /tmp/demo35-ee1048-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
QNUM=$(echo "$LOC" | grep -o '[0-9]*' | tail -1); echo "queue_item=$QNUM"; echo "$QNUM" > /tmp/demo35-ee1048-queue.txt
for i in $(seq 1 40); do
  sleep 10
  if [ -n "$LOC" ]; then Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json"); echo "queue poll $i: $Q" | head -c 1600; echo
    BN=$(echo "$Q" | grep -o '"number":[0-9]*' | tail -1 | grep -o '[0-9]*')
    if echo "$Q" | grep -q '"executable"'; then echo "$BN" > /tmp/demo35-ee1048-buildnum.txt; echo "BUILDNUM=$BN"; break; fi
    echo "$Q" | grep -q '"cancelled":true' && { echo "QUEUE_CANCELLED"; break; }
  fi
done
cat /tmp/demo35-ee1048-buildnum.txt 2>/dev/null || echo "buildnum_missing_yet"
