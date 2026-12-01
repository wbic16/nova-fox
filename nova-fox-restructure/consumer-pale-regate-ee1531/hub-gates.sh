#!/bin/bash
set +e
echo "=== CONSUMER PALE REGATE E2E TRIGGER START (EXACTLY ONCE) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1)
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
BASE=http://100.88.154.1:8080
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "import sys,json; print('queue_items_pre',len(json.load(sys.stdin).get('items',[])))"
PORT=$(cat /tmp/nf-pale-port.txt 2>/dev/null)
if [ -z "$PORT" ]; then for p in $(seq 9595 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else PORT=$p; break; fi; done; echo "$PORT" > /tmp/nf-pale-port.txt; fi
ss -ltn | grep -q ":$PORT " && echo "PORT_${PORT}_BUSY_ABORT" && exit 1 || echo "PORT_${PORT}_FREE"
echo "TRIGGER_PORT:$PORT TREE:builds/demo100 HARNESS:cdp_test3.mjs"
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-pale-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "$BASE/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo100&HARNESS=cdp_test3.mjs&PORT=$PORT")
echo "HTTP:$CODE"; grep -i '^Location:' "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"; echo "$QUEUE" > /tmp/nf-pale-queue.txt
for i in $(seq 1 40); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf-pale-build.txt; echo "QUEUE_ID:$QID"; break; fi
done
echo "=== E2E TRIGGER DONE ==="
