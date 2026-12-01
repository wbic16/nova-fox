#!/bin/bash
set -u
echo "creds file structure (key names + value lengths):"
sudo awk -F= '{print NR": key="$1" len="length($2)}' /var/lib/jenkins/admin-credentials.txt
PW=$(sudo awk -F= '/^password=/{print $2}' /var/lib/jenkins/admin-credentials.txt | tr -d '\r\n ')
echo "PW trimmed length: ${#PW}"
J=http://100.88.154.1:8080
for u in admin wbic16 jenkins; do echo "$u status: $(curl -s -o /dev/null -w '%{http_code}' -u "$u:$PW" "$J/me/api/json")"; done
echo "cli who-am-i (admin):"
java -jar /home/wbic16/jenkins-cli.jar -s $J/ -auth "admin:$PW" who-am-i 2>&1 | head -n 5
echo "=== DONE ==="
