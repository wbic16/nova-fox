#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "token_length=${#TOKEN}"
echo "=== job api (params + last builds) ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=property[parameterDefinitions[name,defaultParameterValue[value]]],builds[number,result,building]" | head -c 2500; echo
echo "=== job config (builders step only) ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/config.xml" | grep -A6 -iE "command|TREE|cdp_test|NF_" | head -60
echo "=== TRIGGER TREE=demo32 ==="
curl -s -i -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo32" | head -12
echo "=== queue check ==="
sleep 5
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[id,task[name],why]" | head -c 1200; echo
ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ 2>/dev/null | tail -5
echo "=== DONE ==="
