#!/bin/bash
set -u
date -Is
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no) token_len=${#TOKEN}"
BASE="http://100.88.154.1:8080"
echo "--- job api retry ---"
curl -sS -m 20 -w '\nHTTP:%{http_code} size:%{size_download}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration],builds[number,result,building]{0,4}" 2>&1 | head -c 3000; echo
echo "--- lastBuild api ---"
curl -sS -m 20 -w '\nHTTP:%{http_code} size:%{size_download}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json?tree=number,result,building,timestamp,duration,displayName" 2>&1 | head -c 2000; echo
echo "--- queue ---"
curl -sS -m 20 -w '\nHTTP:%{http_code} size:%{size_download}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" 2>&1 | head -c 2000; echo
echo "--- build 34 log tail (counts) ---"
tail -5 /var/lib/jenkins/jobs/nova-fox-e2e/builds/34/log 2>&1
grep -Eo '[0-9]+ passed|[0-9]+ failed|passed[^ ]* [0-9]+|FAILED|SUCCESS' /var/lib/jenkins/jobs/nova-fox-e2e/builds/34/log 2>/dev/null | tail -10
echo "--- nextBuildNumber file ---"
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>&1
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/34/ 2>&1
echo DONE
