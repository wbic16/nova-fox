#!/bin/bash
set -u
PORT=""
for p in $(seq 9596 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else PORT=$p; echo "port $p FREE_SELECTED"; break; fi; done
if [ -z "$PORT" ]; then echo "NO_FREE_PORT"; exit 3; fi
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | awk -F: '$1=="builders_api_token"{v=$2; gsub(/^[ \t]+|[ \t\r]+$/,"",v); print v}' | head -1)
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
BASE=http://100.88.154.1:8080
echo "--- job info ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin); print('lastBuild', (d.get('lastBuild') or {}).get('number')); print('lastCompleted', (d.get('lastCompletedBuild') or {}).get('number')); print('nextBuildNumber', d.get('nextBuildNumber'))
" 2>/dev/null || echo "job_api_parse_fail"
LB=$(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print((json.load(sys.stdin).get('lastCompletedBuild') or {}).get('number',''))" 2>/dev/null || true)
echo "lastCompletedBuild: $LB"
echo "$LB" > /tmp/nf-t1763-baseline.txt
if [ -n "$LB" ]; then curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$LB/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin); print('baseline_number', d.get('number')); print('baseline_result', d.get('result')); print('baseline_duration_ms', d.get('duration'))
for a in d.get('actions',[]):
  if a and a.get('parameters'):
    for p in a['parameters']: print('baseline_param', p.get('name'), '=', p.get('value'))
"; curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$LB/consoleText" > /tmp/nf-t1763-baseline-console.txt; grep -E "E2E-SUMMARY" /tmp/nf-t1763-baseline-console.txt || echo "baseline no E2E-SUMMARY"; echo "--- baseline FAIL lines ---"; grep -n "FAIL" /tmp/nf-t1763-baseline-console.txt || echo "baseline no FAIL lines"; fi
echo "TRIGGER_PORT:$PORT TREE:builds/demo173 HARNESS:cdp_test3.mjs"
echo "$PORT" > /tmp/nf-t1763-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-t1763-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "$BASE/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo173&HARNESS=cdp_test3.mjs&PORT=${PORT}")
echo "HTTP:$CODE"
grep -i '^Location:' "$HDRS" || true
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
echo "$QUEUE" > /tmp/nf-t1763-queue.txt
for i in $(seq 1 40); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf-t1763-build.txt; echo "QUEUE_ID:$QID"; break; fi
done
cat /tmp/nf-t1763-trigger-body.txt 2>/dev/null | head -20
