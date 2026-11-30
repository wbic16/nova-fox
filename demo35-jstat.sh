#!/bin/bash
JOB=${1:?job name}
TOK=$(sudo grep 'builders_api_token' /root/ldap-credentials.txt | awk '{print $2}')
J=http://100.88.154.1:8080
curl -s -u "builders:$TOK" "$J/job/$JOB/lastBuild/api/json?tree=building,result,number"
echo
uptime
