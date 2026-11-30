#!/bin/bash
echo '=== keys in credentials file ==='
sudo cut -d= -f1 /var/lib/jenkins/admin-credentials.txt
PW=$(sudo grep '^password=' /var/lib/jenkins/admin-credentials.txt | cut -d= -f2-)
echo "pw length: ${#PW}"
USER=$(sudo grep -i '^user' /var/lib/jenkins/admin-credentials.txt | cut -d= -f2-)
echo "user value length: ${#USER}"
J=http://100.88.154.1:8080
for u in "$USER" admin; do
  [ -z "$u" ] && continue
  code=$(curl -s -o /dev/null -w '%{http_code}' -u "$u:$PW" "$J/api/json")
  echo "auth as [$u] -> HTTP $code"
done
