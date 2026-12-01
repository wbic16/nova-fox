#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
curl -s -D /tmp/demo43-headers2.txt -o /tmp/demo43-trigger-body2.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo43"
LOC=$(grep -i '^Location:' /tmp/demo43-headers2.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
for i in $(seq 1 40); do
  sleep 10
  Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json")
  BN=$(echo "$Q" | grep -o '"number":[0-9]*' | tail -1 | grep -o '[0-9]*')
  if echo "$Q" | grep -q '"executable"'; then echo "$BN" > /tmp/demo43-buildnum2.txt; echo "BUILDNUM=$BN"; break; fi
  echo "$Q" | grep -q '"cancelled":true' && { echo "QUEUE_CANCELLED"; break; }
done
cat /tmp/demo43-buildnum2.txt 2>/dev/null || echo "buildnum_missing_yet"
