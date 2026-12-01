#!/bin/bash
# s2b-state.sh — authoritative Jenkins state for the s2bgate job.
set -u
BASE="http://100.88.154.1:8080"
TOKEN=$(sudo -n sed -n 's/^builders_api_token: *//p' /root/ldap-credentials.txt | tr -d ' \r')
AUTH="builders:$TOKEN"
echo "== job =="
curl -s -u "$AUTH" "$BASE/job/nova-fox-e2e-s2bgate/api/json?tree=nextBuildNumber,lastBuild[number,result,building,timestamp,duration],builds[number,result,building]" | python3 -m json.tool
echo "== queue =="
curl -s -u "$AUTH" "$BASE/queue/api/json?tree=items[task[name],why]" | python3 -m json.tool
echo "== log tail now =="
sudo -n tail -3 /var/lib/jenkins/jobs/nova-fox-e2e-s2bgate/builds/1/log
sudo -n wc -l /var/lib/jenkins/jobs/nova-fox-e2e-s2bgate/builds/1/log
echo "== node process running? =="
pgrep -af 'cdp_test3' | head -3 || echo "no cdp_test3 process"
date -Is
