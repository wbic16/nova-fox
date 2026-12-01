#!/bin/bash
# Item #5 TEST (rerouted): trigger nova-fox-e2e-demo27 TREE=demo43 (baseline re-run), record build number.
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "token_length=${#TOKEN}"
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))  CST=$(TZ=America/Chicago date '+%H:%M:%S')"
echo "=== BEFORE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building],nextBuildNumber"; echo
echo "=== TRIGGER TREE=demo43 ==="
curl -s -D /tmp/item5-headers.txt -o /tmp/item5-trigger-body.txt -w "trigger_http=%{http_code}\n" \
  -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo43"
LOC=$(grep -i '^Location:' /tmp/item5-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
for i in $(seq 1 40); do
  sleep 10
  Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json")
  if echo "$Q" | grep -q '"executable"'; then
    BN=$(echo "$Q" | grep -o '"number":[0-9]*' | tail -1 | grep -o '[0-9]*')
    echo "$BN" > /tmp/item5-buildnum.txt
    echo "BUILDNUM=$BN"
    break
  fi
  echo "$Q" | grep -q '"cancelled":true' && { echo "QUEUE_CANCELLED"; break; }
  echo "queue poll $i: waiting"
done
cat /tmp/item5-buildnum.txt 2>/dev/null || echo "buildnum_missing_yet"
