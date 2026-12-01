#!/bin/bash
set -u
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no) token_len=${#TOKEN}"
BASE="http://100.88.154.1:8080"
echo "--- root api ---"
curl -s -i -u "builders:$TOKEN" "$BASE/api/json?tree=nodeName" 2>&1 | head -20; echo "curl_exit=$?"
echo "--- job list matching nova ---"
curl -s -u "builders:$TOKEN" "$BASE/api/json?tree=jobs[name]" 2>&1 | tr ',' '\n' | grep -i nova | head -40; echo
for JOB in nova-fox-e2e nova-fox-e2e-p2dig-probe55 nova-fox-e2e-gdial-probe nova-fox-e2e-t1place-probe; do
  echo "--- $JOB raw ---"
  curl -s -i -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild[number,result,building]" 2>&1 | head -20; echo "curl_exit=$?"
done
echo "--- queue raw ---"
curl -s -i -u "builders:$TOKEN" "$BASE/queue/api/json" 2>&1 | head -20
echo "--- f12fixes recent ---"
find /home/wbic16/nf-env/areas/f12fixes -type f -mmin -20 -printf '%TY-%Tm-%TdT%TH:%TM:%TS %p\n' 2>/dev/null | sort | tail -20
cat /home/wbic16/nf-env/registry/unit-t3lite.result 2>/dev/null; echo
ls -lt /home/wbic16/nf-env/registry/ 2>/dev/null | head -20
