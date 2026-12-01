#!/bin/bash
set +e
echo "=== CONSUMER EE1579 QG-S1 UNIT + E2E TRIGGER START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo/builds/demo114 || exit 1
echo "demo114_index_sha=$(sha256sum index.html)"
grep -n "NF_PORT" cdp_test3.mjs | head -2
node test3.mjs > /tmp/unit-ee1579.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1579.log | tail -5; tail -3 /tmp/unit-ee1579.log
echo "=== E2E TRIGGER (EXACTLY ONCE) ==="
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items_pre',len(json.load(sys.stdin).get('items',[])))"
PORT=9605
ss -ltn | grep -q ":$PORT " && echo "PORT_${PORT}_BUSY_ABORT" && exit 1 || echo "PORT_${PORT}_FREE"
echo "$PORT" > /tmp/nf-ee1579-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-ee1579-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo114&HARNESS=cdp_test3.mjs&PORT=$PORT")
echo "HTTP:$CODE"; grep -i '^Location:' "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"; echo "$QUEUE" > /tmp/nf-ee1579-queue.txt
for i in $(seq 1 30); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf-ee1579-build.txt; break; fi
done
echo "=== GATES TRIGGER DONE ==="
