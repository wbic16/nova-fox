#!/bin/bash
set -u
echo "=== RUNNER ==="
cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>&1 || sudo cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>&1
echo "=== LAST BUILD 30 console head ==="
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/30/consoleText" | head -40
