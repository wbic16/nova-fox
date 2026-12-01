#!/bin/sh
set -u
echo "LISTEN:"
ss -ltnp 2>/dev/null | grep -E '8080|jenkins' || ss -ltn | head -n 40
echo "PS:"
ps aux | grep -i jenkins | grep -v grep | head
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN=${#TOKEN}"
for cand in "http://100.88.154.1:8080" "http://localhost:8080" "http://127.0.0.1:8080"; do
  echo "TRY $cand"
  curl -v -s -u "builders:$TOKEN" "$cand/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building,timestamp],lastCompletedBuild[number],lastSuccessfulBuild[number],lastFailedBuild[number],nextBuildNumber" 2>&1 | head -n 60
  echo "---"
done
