#!/bin/bash
set -u
PW=$(sudo awk -F= '/^password=/{print $2}' /var/lib/jenkins/admin-credentials.txt)
echo "PW length: ${#PW}"
echo "creds file keys (names only):"
sudo cut -d= -f1 /var/lib/jenkins/admin-credentials.txt
J=http://100.88.154.1:8080
echo "no-auth status: $(curl -s -o /dev/null -w '%{http_code}' "$J/api/json")"
echo "auth status: $(curl -s -o /dev/null -w '%{http_code}' -u "admin:$PW" "$J/api/json")"
echo "auth whoami status: $(curl -s -o /dev/null -w '%{http_code}' -u "admin:$PW" "$J/me/api/json")"
curl -s -u "admin:$PW" "$J/me/api/json" | head -c 300; echo
echo "=== DONE ==="
