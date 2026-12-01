#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
[ -n "$TOKEN" ] || { echo "TOKEN_EMPTY"; exit 2; }
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/24/consoleText" > /tmp/demo41-console24.txt
echo "lines=$(wc -l < /tmp/demo41-console24.txt)"
echo "=== HEAD ==="; head -40 /tmp/demo41-console24.txt
echo "=== ALL FAIL ==="; grep -n 'FAIL' /tmp/demo41-console24.txt
echo "=== LAST 30 OK before abort ==="; grep -n '  ok' /tmp/demo41-console24.txt | tail -30
echo "=== parameters of build 24 ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/24/api/json?tree=actions[parameters[name,value]],result,building,duration,displayName,url" ; echo
echo "=== recent builds of job ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=builds[number,result,building]{0,8}"; echo
for n in 20 21 22 23; do echo "--- build $n params/result ---"; curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$n/api/json?tree=actions[parameters[name,value]],result,duration"; echo; done
