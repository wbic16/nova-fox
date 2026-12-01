#!/bin/bash
# Poll Jenkins for the queued Item #5 e2e build until complete; save console.
TOKEN=$(sudo awk -F: '/builders_api_token/{print $2}' /root/ldap-credentials.txt | tr -d ' \r\n')
BASE=http://100.88.154.1:8080
JOB=nova-fox-e2e-demo27
# find executable build number for queue item 502
for i in $(seq 1 40); do
  EXEC=$(curl -s -u "builders:$TOKEN" "$BASE/queue/item/502/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); e=d.get("executable") or {}; print(e.get("number",""))' 2>/dev/null)
  [ -n "$EXEC" ] && break
  sleep 15
done
echo "BUILD_NUMBER=$EXEC"
[ -z "$EXEC" ] && { echo "NO_EXECUTABLE"; exit 1; }
echo "$EXEC" > /tmp/item5-build-number.txt
for i in $(seq 1 80); do
  JSON=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$EXEC/api/json")
  BUILDING=$(echo "$JSON" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("building"))' 2>/dev/null)
  if [ "$BUILDING" = "False" ]; then
    echo "$JSON" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("RESULT="+str(d.get("result"))); print("DURATION_MS="+str(d.get("duration")))'
    break
  fi
  sleep 30
done
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$EXEC/consoleText" > /tmp/item5-b34.log
echo "console_bytes=$(stat -c %s /tmp/item5-b34.log)"
tail -30 /tmp/item5-b34.log
