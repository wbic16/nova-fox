#!/bin/bash
set -u
TOKEN=$(sudo -n grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf1356-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo73&PORT=9531")
echo "HTTP:$CODE"
cat "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
echo "$QUEUE" > /tmp/nf1356-queue.txt
for i in $(seq 1 30); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  echo "poll $i executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf1356-build.txt; break; fi
done
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>/dev/null; echo " <- nextBuildNumber now"
