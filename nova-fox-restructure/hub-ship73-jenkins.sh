#!/bin/bash
set +e
echo "=== SHIP73 JENKINS TRIGGER+POLL START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"; JOB="nova-fox-e2e"
echo "=== BEFORE ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building],nextBuildNumber"; echo
echo "=== TRIGGER TREE=builds/demo73 PORT=9527 ==="
curl -s -D /tmp/ship73-headers.txt -o /tmp/ship73-body.txt -w "trigger_http=%{http_code}\n" -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=builds%2Fdemo73&PORT=9527"
LOC=$(grep -i '^Location:' /tmp/ship73-headers.txt | tr -d '\r' | awk '{print $2}')
echo "queue_location=$LOC"
BN=""
for i in $(seq 1 90); do
  sleep 10
  if [ -n "$LOC" ]; then Q=$(curl -s -u "builders:$TOKEN" "${LOC}api/json")
    if echo "$Q" | grep -q '"executable"'; then BN=$(echo "$Q" | grep -o '"number":[0-9]*' | tail -1 | grep -o '[0-9]*'); echo "BUILDNUM=$BN"; break; fi
    echo "$Q" | grep -q '"cancelled":true' && { echo "QUEUE_CANCELLED"; break; }
  fi
  echo "queue poll $i waiting"
done
[ -z "$BN" ] && { echo "STOP_NO_BUILDNUM"; exit 4; }
echo "$BN" > /tmp/ship73-buildnum.txt
echo "=== POLL BUILD $BN ==="
for i in $(seq 1 120); do
  R=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration")
  echo "poll $i $(date -Is): $R"
  echo "$R" | grep -q '"building":false' && break
  sleep 20
done
echo "=== FINAL ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration,timestamp"; echo
LOG=/tmp/ship73-jenkins$BN.log
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > $LOG
echo "console_bytes=$(stat -c %s $LOG)"
grep -aE "E2E-BEGIN|E2E-SUMMARY|E2E-END" $LOG | tail -10
grep -aE "[0-9]+ passed|[0-9]+ failed" $LOG | tail -5
echo "=== FAIL LINES ==="
grep -a "FAIL  " $LOG
echo "=== DONE JENKINS ==="
