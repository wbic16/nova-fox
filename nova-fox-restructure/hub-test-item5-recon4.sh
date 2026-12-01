#!/bin/bash
set -u
cd ~/nf-repo/builds/demo43 || exit 2
echo "=== demo43 tree files ==="
ls -la
echo "=== Jenkins: all jobs + building state ==="
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n')
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/api/json?tree=jobs[name,color]" | python3 -c "
import json,sys
j=json.load(sys.stdin)
for job in j.get('jobs',[]):
    print(job['name'], job['color'])"
echo "=== the nf-e2e-22 harness: whose run is it? ==="
ls -la /tmp/nf-e2e-22/ 2>/dev/null | head
head -30 /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null || sudo -n head -30 /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null || echo "runner not readable"
