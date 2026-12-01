#!/bin/bash
set -u
PW=$(sudo awk -F= '/^password=/{print $2}' /var/lib/jenkins/admin-credentials.txt)
J=http://100.88.154.1:8080
echo "=== jobs ==="
curl -s -u "admin:$PW" "$J/api/json?tree=jobs[name,color]" | tr ',' '\n' | grep -i 'name' | head -n 40
echo "=== computers ==="
curl -s -u "admin:$PW" "$J/computer/api/json?tree=computer[displayName,offline,numExecutors]" | head -c 1200; echo
echo "=== any nova job? ==="
curl -s -u "admin:$PW" "$J/api/json?tree=jobs[name]" | grep -io 'nova[a-z-]*' | sort -u || echo "no nova jobs"
echo "=== DONE ==="
