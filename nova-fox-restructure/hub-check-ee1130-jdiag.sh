#!/bin/bash
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
BASE="http://100.88.154.1:8080"
echo "--- all jobs raw ---"
curl -s -i -u "builders:$TOKEN" "$BASE/api/json?tree=jobs[name,url]" 2>&1 | tail -c 2000; echo
echo "--- view all ---"
curl -s -u "builders:$TOKEN" "$BASE/view/all/api/json?tree=jobs[name]" 2>&1 | tail -c 2000; echo
echo "--- job direct status code only ---"
for J in nova-fox-e2e nova-fox-e2e-p2dig-probe55 nova-fox-e2e-gdial-probe nova-fox-e2e-t1place-probe; do echo -n "$J "; curl -s -o /tmp/out.txt -w "%{http_code} size=%{size_download}\n" -u "builders:$TOKEN" "$BASE/job/$J/api/json"; cat /tmp/out.txt; echo; done
ls /var/lib/jenkins/jobs/ 2>/dev/null | grep -i nova; sudo -n ls /var/lib/jenkins/jobs/ 2>/dev/null | grep -i nova | head -20
