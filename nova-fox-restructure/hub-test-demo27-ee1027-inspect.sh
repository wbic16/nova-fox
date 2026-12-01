#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
echo "=== job config.xml (sudo) ==="
sudo cat /var/lib/jenkins/jobs/nova-fox-e2e-demo27/config.xml 2>&1 | head -200
echo "=== api json raw builders ==="
curl -s -i -u "builders:$TOKEN" "$BASE/job/$JOB/api/json" | head -100
echo "=== try build with empty data ==="
curl -s -i -u "builders:$TOKEN" -X POST "$BASE/job/$JOB/build" --data '' | head -40
echo "--- builds after empty-data attempt ---"
ls /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=lastBuild%5Bnumber%2Cbuilding%2Cresult%5D" ; echo
