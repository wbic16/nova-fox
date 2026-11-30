#!/bin/bash
JOB=${1:?job name}
TOK=$(sudo grep 'builders_api_token' /root/ldap-credentials.txt | awk '{print $2}')
J=http://100.88.154.1:8080
CRUMB=$(curl -s -u "builders:$TOK" "$J/crumbIssuer/api/json" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["crumbRequestField"]+":"+d["crumb"])')
code=$(curl -s -o /dev/null -w '%{http_code}' -u "builders:$TOK" -H "$CRUMB" -X POST "$J/job/$JOB/build")
echo "trigger $JOB -> HTTP $code"
