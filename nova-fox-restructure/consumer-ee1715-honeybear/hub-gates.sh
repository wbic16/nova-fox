#!/bin/bash
set +e
rm -rf ~/nf-repo/builds/demo164
cp -a ~/nf-consumer-ee1715/builds/demo164 ~/nf-repo/builds/demo164; echo "materialize_exit=$?"
cd ~/nf-repo/builds/demo164 || { echo ABORT; exit 1; }
echo "demo164_index_sha=$(sha256sum index.html)"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(echo "$RAW" | grep -oP 'builders_api_token:\s*\K\S+' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
PORT=""; for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else PORT=$p; echo "port $p FREE_SELECTED"; break; fi; done
echo "$PORT" > /tmp/nf-ee1715-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-ee1715-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo164&HARNESS=cdp_test3.mjs&PORT=$PORT")
echo "HTTP:$CODE"; grep -i '^Location:' "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}'); echo "QUEUE_URL:$QUEUE"; echo "$QUEUE" > /tmp/nf-ee1715-queue.txt
for i in $(seq 1 30); do sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN QUEUE_ID:$QID"; echo "$BN" > /tmp/nf-ee1715-build.txt; break; fi
done
echo "=== TRIGGER DONE ==="
