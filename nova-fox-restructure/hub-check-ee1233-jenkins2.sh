#!/bin/bash
set -u
date -Is
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
BASE="http://100.88.154.1:8080"
echo "--- job api (curl -g) ---"
curl -g -sS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=nextBuildNumber,lastBuild[number,result,building],builds[number,result,building]{0,4}" 2>&1 | head -c 3000; echo
echo "--- queue (curl -g) ---"
curl -g -sS -m 20 -w '\nHTTP:%{http_code}\n' -u "builders:$TOKEN" "$BASE/queue/api/json?tree=items[task[name],why]" 2>&1 | head -c 2000; echo
echo "--- executors (curl -g) ---"
curl -g -sS -m 20 -u "builders:$TOKEN" "$BASE/computer/api/json?tree=computer[displayName,executors[currentExecutable[url,fullDisplayName]]]" 2>&1 | head -c 2000; echo
echo DONE
