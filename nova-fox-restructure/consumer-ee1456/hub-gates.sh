#!/bin/bash
set +e
echo "=== CONSUMER EE1456 E2E TRIGGER START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
TOKEN=$(grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//;s/[[:space:]]*$//' | tr -d '"' | tr -d "'")
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//;s/[[:space:]]*$//' | tr -d '"' | tr -d "'"); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items_pre',len(json.load(sys.stdin).get('items',[])))"
ss -ltn | grep ":9582 " && echo "PORT_BUSY" || echo "PORT_9582_FREE"
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf1456-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo92&HARNESS=cdp_test3.mjs&PORT=9582")
echo "HTTP:$CODE"; grep -i '^Location:' "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"; echo "$QUEUE" > /tmp/nf1456-queue.txt
for i in $(seq 1 30); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf1456-build.txt; break; fi
done
echo "=== E2E TRIGGER DONE ==="
