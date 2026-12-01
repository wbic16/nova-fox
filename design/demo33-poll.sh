#!/bin/bash
# usage: demo33-poll.sh <job> [buildno]
JOB=$1
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
BASE=http://100.88.154.1:8080
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=builds[number,building,result]" | head -c 400
echo
