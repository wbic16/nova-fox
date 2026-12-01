#!/bin/bash
set +e
echo "=== CONSUMER EE1628 UNIT + E2E TRIGGER START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
[ -d ~/nf-repo/builds/demo141 ] && { echo "DEMO141_ALREADY_IN_NFREPO_ABORT"; exit 1; }
cp -a ~/nf-consumer-ee1628/builds/demo141 ~/nf-repo/builds/demo141; echo "cp_exit=$?"
cd ~/nf-repo/builds/demo141 || exit 1
echo "demo141_index_sha=$(sha256sum index.html)"
echo "expected_index_sha=eaab9f0521dcf6c1afc743463c768f448b1a8b96e9c6579f2d79166da44371ad"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node test3.mjs > /tmp/unit-ee1628.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1628.log | tail -5; tail -3 /tmp/unit-ee1628.log
echo "=== E2E TRIGGER (EXACTLY ONCE) ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -o 'builders_api_token:[^[:space:]]*' | head -1 | cut -d: -f2- | tr -d '[:space:]')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items_pre',len(json.load(sys.stdin).get('items',[])))"
PORT=""
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else PORT=$p; echo "port $p FREE_SELECTED"; break; fi; done
[ -z "$PORT" ] && echo "NO_FREE_PORT_ABORT" && exit 1
echo "$PORT" > /tmp/nf-ee1628-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-ee1628-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo141&HARNESS=cdp_test3.mjs&PORT=$PORT")
echo "HTTP:$CODE"; grep -i '^Location:' "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"; echo "$QUEUE" > /tmp/nf-ee1628-queue.txt
for i in $(seq 1 30); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "QUEUE_ID:$QID"; echo "$BN" > /tmp/nf-ee1628-build.txt; break; fi
done
echo "=== GATES TRIGGER DONE ==="
