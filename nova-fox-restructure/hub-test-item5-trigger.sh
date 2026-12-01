#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "token_length=${#TOKEN}"
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== BEFORE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building],nextBuildNumber"; echo
echo "=== TRIGGER TREE=demo43 ==="
curl -s -D /tmp/demo43-test-headers.txt -o /tmp/demo43-test-trigger-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo43"
cat /tmp/demo43-test-headers.txt; echo "---body---"; cat /tmp/demo43-test-trigger-body.txt; echo
LOC=$(grep -i '^Location:' /tmp/demo43-test-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
QNUM=$(echo "$LOC" | sed 's:/*$::' | grep -o '[0-9]*$'); echo "queue_item=$QNUM"; echo "$QNUM" > /tmp/demo43-test-queue.txt
for i in $(seq 1 40); do
  sleep 10
  if [ -n "$LOC" ]; then Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json"); echo "queue poll $i: $(echo "$Q" | head -c 500)"
    BN=$(echo "$Q" | grep -o '"number":[0-9]*' | tail -1 | grep -o '[0-9]*')
    if echo "$Q" | grep -q '"executable"'; then echo "$BN" > /tmp/demo43-test-buildnum.txt; echo "BUILDNUM=$BN"; break; fi
    echo "$Q" | grep -q '"cancelled":true' && { echo "QUEUE_CANCELLED"; break; }
  fi
done
cat /tmp/demo43-test-buildnum.txt 2>/dev/null || echo "buildnum_missing_yet"
