#!/bin/bash
set -u
JU=$(sudo awk -F= '/^user=/{print $2}' /var/lib/jenkins/admin-credentials.txt | tr -d '\r\n ')
PW=$(sudo awk -F= '/^password=/{print $2}' /var/lib/jenkins/admin-credentials.txt | tr -d '\r\n ')
J=http://100.88.154.1:8080
echo "file-user status: $(curl -s -o /dev/null -w '%{http_code}' -u "$JU:$PW" "$J/me/api/json")"
java -jar /home/wbic16/jenkins-cli.jar -s $J/ -auth "$JU:$PW" who-am-i 2>&1 | head -n 4
echo "=== jobs (file-user auth) ==="
curl -s -u "$JU:$PW" "$J/api/json?tree=jobs[name,color]" | head -c 1500; echo
echo "=== DONE ==="
