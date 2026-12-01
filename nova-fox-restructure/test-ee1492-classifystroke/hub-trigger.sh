#!/bin/bash
set -u
PORT=9593
if ss -ltn 2>/dev/null | grep -q ":$PORT "; then echo "PORT_${PORT}_BUSY"; exit 3; else echo "PORT_${PORT}_FREE"; fi
# token extraction hub-side only, value never printed
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf "%s" "$RAW" | grep "builders_api_token:" | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d '"'"'"' \r')
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
BASE=http://100.88.154.1:8080
echo "--- job params / recent builds 95,93 ---"
for bn in 95 93; do echo "build $bn:"; curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$bn/api/json" | python3 -c "
import sys,json
try:
 d=json.load(sys.stdin); print('result',d.get('result'))
 for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []: print(p.get('name'),p.get('value'))
except Exception as e: print('parse',e)
"; done
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin); print('lastBuild', (d.get('lastBuild') or {}).get('number'))
for p in d.get('property',[]):
 for pd in p.get('parameterDefinitions',[]) or []: print('paramdef',pd.get('name'),pd.get('defaultParameterValue',{}).get('value') if isinstance(pd.get('defaultParameterValue'),dict) else pd.get('defaultParameterValue'))
" 2>/dev/null || echo "job_api_parse_fail"
echo "TRIGGER_PORT:$PORT TREE:builds/demo95 HARNESS:cdp_test3.mjs"
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf1492-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "$BASE/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo95&HARNESS=cdp_test3.mjs&PORT=${PORT}")
echo "HTTP:$CODE"
grep -i '^Location:' "$HDRS" || true
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
echo "$QUEUE" > /tmp/nf1492-queue.txt
for i in $(seq 1 40); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf1492-build.txt; echo "QUEUE_ID:$QID"; break; fi
done
cat /tmp/nf1492-trigger-body.txt 2>/dev/null | head -20
