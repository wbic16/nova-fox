#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
[ -n "$TOKEN" ] || { echo TOKEN_EMPTY; exit 2; }
for n in 24 25 26 27; do
 echo "=== BUILD $n api ==="
 curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$n/api/json?tree=number,result,building,duration,queueId,actions[parameters[name,value]]"; echo
 curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$n/consoleText" > /tmp/demo42-probe-console-$n.txt
 echo "console $n lines=$(wc -l < /tmp/demo42-probe-console-$n.txt) bytes=$(wc -c < /tmp/demo42-probe-console-$n.txt) ok=$(grep -c '  ok' /tmp/demo42-probe-console-$n.txt) FAIL=$(grep -c 'FAIL' /tmp/demo42-probe-console-$n.txt)"
 grep -E 'passed.*failed' /tmp/demo42-probe-console-$n.txt | tail -3
 echo "--- tail $n ---"; tail -25 /tmp/demo42-probe-console-$n.txt
done
echo "=== JOB CONFIG shell snippet ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/config.xml" | head -c 4000; echo
