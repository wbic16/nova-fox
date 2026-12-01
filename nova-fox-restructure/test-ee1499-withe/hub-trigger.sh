#!/bin/bash
set -u
PORT=9594
if ss -ltn 2>/dev/null | grep -q ":$PORT "; then echo "PORT_${PORT}_BUSY"; exit 3; else echo "PORT_${PORT}_FREE"; fi
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf "%s" "$RAW" | grep "builders_api_token:" | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d '"'"'"' \r')
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
BASE=http://100.88.154.1:8080
echo "--- job info ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin); print('lastBuild', (d.get('lastBuild') or {}).get('number')); print('lastCompleted', (d.get('lastCompletedBuild') or {}).get('number'))
" 2>/dev/null || echo "job_api_parse_fail"
echo "TRIGGER_PORT:$PORT TREE:builds/demo96 HARNESS:cdp_test3.mjs"
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf1499-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "$BASE/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo96&HARNESS=cdp_test3.mjs&PORT=${PORT}")
echo "HTTP:$CODE"
grep -i '^Location:' "$HDRS" || true
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
echo "$QUEUE" > /tmp/nf1499-queue.txt
for i in $(seq 1 40); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf1499-build.txt; echo "QUEUE_ID:$QID"; break; fi
done
cat /tmp/nf1499-trigger-body.txt 2>/dev/null | head -20
