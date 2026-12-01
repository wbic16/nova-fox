#!/bin/bash
set -u
TOKEN=$(sudo -n grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf1352-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo73&PORT=9531")
echo "HTTP:$CODE"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
for i in $(seq 1 20); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print('executable:', e.get('number') if e else None, 'why:', (d.get('why') or '')[:80])" 2>/dev/null && break_on_num=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null)
  if [ -n "${break_on_num:-}" ]; then echo "BUILD_NUMBER:$break_on_num"; break; fi
done
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>/dev/null; echo " <- nextBuildNumber now"
