#!/bin/bash
set -u
date -Is; cat /home/wbic16/hub-japi.sh; echo "---japi cat done---"
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration]" 2>&1 | head -c 2000; echo
echo "---queue---"
curl -gsS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" 2>&1 | head -c 2000; echo
echo "---executors---"
curl -gsS -m 20 -u "builders:$TOKEN" "$BASE/computer/api/json?tree=computer[displayName,executors[currentExecutable[url,fullDisplayName]]]" 2>&1 | head -c 2000; echo
echo "---lastBuild---"
curl -gsS -m 20 -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json?tree=number,result,building,timestamp,duration" 2>&1 | head -c 2000; echo
echo DONE
