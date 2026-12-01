#!/bin/bash
# Item #5 TEST: trigger + poll Jenkins nova-fox-e2e-demo27 TREE=demo43
TOKEN=$(sudo awk -F: '/builders_api_token/{print $2}' /root/ldap-credentials.txt | tr -d ' \r\n')
BASE=http://100.88.154.1:8080
JOB=nova-fox-e2e-demo27
echo "token_len=${#TOKEN}"
echo "--- lastBuild before trigger:"
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building]"
echo
echo "--- trigger:"
curl -s -i -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/buildWithParameters?TREE=demo43" | head -15
sleep 5
echo "--- queue / lastBuild after trigger:"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[why,params]" | head -c 600
echo
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building],nextBuildNumber"
echo
