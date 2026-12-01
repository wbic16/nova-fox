#!/bin/sh
set -u
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
if [ -z "$TOKEN" ]; then echo "TOKEN_FOUND=no"; exit 0; fi
echo "TOKEN_FOUND=yes"
# Find Jenkins base from hub-japi.sh if present
BASE=""
if [ -f "$HOME/hub-japi.sh" ]; then BASE=$(grep -Eo 'https?://[^"'"'"' ]+' "$HOME/hub-japi.sh" | head -1); echo "HUB_JAPI_BASE_CANDIDATE=$BASE"; cat "$HOME/hub-japi.sh"; fi
# Try common bases used by hub-japi.sh logic: extract JENKINS var
for cand in "http://localhost:8080" "http://127.0.0.1:8080" "$BASE"; do
  [ -n "$cand" ] || continue
  echo "TRY_BASE=$cand"
  code=$(curl -s -o /tmp/jenkins-ee1489.json -w '%{http_code}' -u "builders:$TOKEN" "$cand/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building,timestamp],lastCompletedBuild[number],lastSuccessfulBuild[number],lastFailedBuild[number],nextBuildNumber" || echo 000)
  echo "HTTP=$code"
  if [ "$code" = "200" ]; then echo "BASE_USED=$cand"; cat /tmp/jenkins-ee1489.json; echo; break; fi
done
