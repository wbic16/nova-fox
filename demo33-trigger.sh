#!/bin/bash
# usage: demo33-trigger.sh <job>
set -e
JOB=$1
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
BASE=http://100.88.154.1:8080
CRUMB=$(curl -s -u "builders:$TOKEN" "$BASE/crumbIssuer/api/json" | sed -n 's/.*"crumb":"\([^"]*\)".*/\1/p')
code=$(curl -s -o /dev/null -w '%{http_code}' -u "builders:$TOKEN" -H "Jenkins-Crumb: $CRUMB" -X POST "$BASE/job/$JOB/build")
echo "trigger $JOB -> $code"
sleep 5
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/lastBuild/api/json?tree=number,building" 
echo
