#!/bin/bash
set -u
JU=$(sudo sed -n 's/^user=//p' /var/lib/jenkins/admin-credentials.txt | tr -d '\r\n')
PW=$(sudo sed -n 's/^password=//p' /var/lib/jenkins/admin-credentials.txt | tr -d '\r\n')
echo "full PW length: ${#PW} (awk-truncated was 32)"
J=http://100.88.154.1:8080
echo "file-user status: $(curl -s -o /dev/null -w '%{http_code}' -u "$JU:$PW" "$J/me/api/json")"
echo "admin status: $(curl -s -o /dev/null -w '%{http_code}' -u "admin:$PW" "$J/me/api/json")"
curl -s -u "$JU:$PW" "$J/api/json?tree=jobs[name,color]" | head -c 1200; echo
echo "=== DONE ==="
