#!/bin/bash
JOB=${1:-nova-fox-e2e-demo34-probe}
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
BASE=http://100.88.154.1:8080
echo "queue:"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name]]" | head -c 300; echo
echo "lastBuild:"
curl -s -w '\nhttp:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/$JOB/lastBuild/api/json?tree=number,building,result,estimatedDuration" | head -c 400; echo
ls /var/lib/jenkins/jobs/$JOB/builds/ 2>/dev/null || sudo ls /var/lib/jenkins/jobs/$JOB/builds/ 2>/dev/null | tail -3
