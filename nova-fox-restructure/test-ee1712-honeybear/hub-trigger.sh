#!/bin/bash
set -u
PORT=""
for p in $(seq 9596 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else PORT=$p; echo "port $p FREE_SELECTED"; break; fi; done
if [ -z "$PORT" ]; then echo "NO_FREE_PORT"; exit 3; fi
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
echo "--- baseline last completed build detail ---"
LB=$(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print((json.load(sys.stdin).get('lastCompletedBuild') or {}).get('number',''))" 2>/dev/null || true)
echo "lastCompletedBuild: $LB"
if [ -n "$LB" ]; then curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$LB/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin); print('baseline_number', d.get('number')); print('baseline_result', d.get('result')); print('baseline_duration_ms', d.get('duration'))
"; curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$LB/consoleText" | grep -E "E2E-SUMMARY" || echo "baseline no E2E-SUMMARY"; fi
echo "TRIGGER_PORT:$PORT TREE:builds/demo163 HARNESS:cdp_test3.mjs"
echo "$PORT" > /tmp/nf-t1712-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-t1712-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "$BASE/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo163&HARNESS=cdp_test3.mjs&PORT=${PORT}")
echo "HTTP:$CODE"
grep -i '^Location:' "$HDRS" || true
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
echo "$QUEUE" > /tmp/nf-t1712-queue.txt
for i in $(seq 1 40); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf-t1712-build.txt; echo "QUEUE_ID:$QID"; break; fi
done
cat /tmp/nf-t1712-trigger-body.txt 2>/dev/null | head -20
