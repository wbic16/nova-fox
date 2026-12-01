#!/bin/bash
set +e
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed -E 's/^builders_api_token:[[:space:]]*//' | tr -d ' \r\n')
echo "TOKEN_LEN=${#TOKEN}"
BASE=http://100.88.154.1:8080
for JOB in nova-fox-e2e nova-fox-e2e-p2dig-probe; do
  echo "===JOB $JOB==="
  curl -s -w "\nHTTP:%{http_code}\n" -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=name,lastBuild[number,result,building],lastSuccessfulBuild[number,result],lastFailedBuild[number,result],nextBuildNumber,builds[number,result,building]{0,5}" 
  echo
done
echo "===LASTBUILD_CONSOLE_119_nova-fox-e2e==="
curl -s -w "\nHTTP:%{http_code}\n" -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/119/consoleText" -o /tmp/nf-console-119.txt; echo "bytes:"; wc -c /tmp/nf-console-119.txt; grep -n -i "fox-vision\|menu-gate\|rift-slope\|slope\|crossHome\|crossed" /tmp/nf-console-119.txt | head -120; echo "---FAIL lines---"; grep -n "FAIL" /tmp/nf-console-119.txt | head -120; tail -40 /tmp/nf-console-119.txt
cp /tmp/nf-console-119.txt ~/nf-console-119-copy.txt 2>/dev/null; ls -l /tmp/nf-console-119.txt
