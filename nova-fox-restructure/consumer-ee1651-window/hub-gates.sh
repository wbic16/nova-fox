#!/bin/bash
set +e
echo "=== CONSUMER EE1651 E2E TRIGGER ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
# materialize tree into nf-repo for Jenkins (test materialization only, removed after)
rm -rf ~/nf-repo/builds/demo153
cp -a ~/nf-consumer-ee1651/builds/demo153 ~/nf-repo/builds/demo153; echo "materialize_exit=$?"
cd ~/nf-repo/builds/demo153 || { echo "MATERIALIZATION_MISSING_ABORT"; exit 1; }
echo "demo153_index_sha=$(sha256sum index.html)"
/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1; echo "chrome_check_exit=$?"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '\r')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items_pre',len(json.load(sys.stdin).get('items',[])))"
PORT=""
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else PORT=$p; echo "port $p FREE_SELECTED"; break; fi; done
[ -z "$PORT" ] && echo "NO_FREE_PORT_ABORT" && exit 1
echo "$PORT" > /tmp/nf-ee1651-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-ee1651-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo153&HARNESS=cdp_test3.mjs&PORT=$PORT")
echo "HTTP:$CODE"; grep -i '^Location:' "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"; echo "$QUEUE" > /tmp/nf-ee1651-queue.txt
for i in $(seq 1 30); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "QUEUE_ID:$QID"; echo "$BN" > /tmp/nf-ee1651-build.txt; break; fi
done
echo "=== TRIGGER DONE ==="
