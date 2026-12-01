#!/bin/bash
set -u
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"; date -Is
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"; JOB="nova-fox-e2e"
echo "=== BEFORE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building],nextBuildNumber"; echo
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name]]"; echo
echo "=== TRIGGER TREE=../nf-consumer-item6/builds/demo68 PORT=9509 ==="
curl -s -D /tmp/demo68-headers.txt -o /tmp/demo68-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=..%2Fnf-consumer-item6%2Fbuilds%2Fdemo68&PORT=9509"
cat /tmp/demo68-headers.txt; echo "---body---"; cat /tmp/demo68-body.txt; echo
LOC=$(grep -i '^Location:' /tmp/demo68-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"; echo "$LOC" > /tmp/demo68-queue.txt
for i in $(seq 1 40); do
  sleep 10
  if [ -n "$LOC" ]; then Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json"); echo "queue poll $i: $(echo "$Q" | head -c 400)"
    if echo "$Q" | grep -q '"executable"'; then BN=$(echo "$Q" | grep -o '"number":[0-9]*' | tail -1 | grep -o '[0-9]*'); echo "$BN" > /tmp/demo68-buildnum.txt; echo "BUILDNUM=$BN"; break; fi
    echo "$Q" | grep -q '"cancelled":true' && { echo "QUEUE_CANCELLED"; break; }
  fi
done
cat /tmp/demo68-buildnum.txt 2>/dev/null || echo "buildnum_missing_yet"
