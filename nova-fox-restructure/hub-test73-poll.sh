#!/bin/bash
set +e
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r')
BASE="http://100.88.154.1:8080"; JOB="nova-fox-e2e"; BN=51
for i in $(seq 1 90); do
  R=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration")
  echo "poll $i $(date -Is): $R"
  echo "$R" | grep -q '"building":false' && break
  sleep 20
done
echo "=== FINAL ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration,timestamp"; echo
LOG=/tmp/demo73-jenkins51.log
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > $LOG
echo "console_bytes=$(stat -c %s $LOG)"
grep -aE "E2E-BEGIN|E2E-SUMMARY|E2E-END" $LOG | tail -10
grep -aE "[0-9]+ passed|[0-9]+ failed" $LOG | tail -5
echo "=== FAIL LINES ==="
grep -a "FAIL  " $LOG | head -40
echo "=== DONE POLL ==="
