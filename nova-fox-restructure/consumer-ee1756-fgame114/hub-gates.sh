#!/bin/bash
set +e
TOKEN=$( { cat /root/ldap-credentials.txt 2>/dev/null || sudo -n cat /root/ldap-credentials.txt 2>/dev/null; } | awk -F: '/^builders_api_token:/{v=$2; gsub(/^[ \t]+|[ \t]+$/,"",v); print v}' )
echo "TOKEN_LEN:${#TOKEN}"
rm -rf ~/nf-repo/builds/demo172
cp -a ~/nf-consumer-ee1756/builds/demo172 ~/nf-repo/builds/demo172; echo "materialize_exit=$?"
cd ~/nf-repo/builds/demo172 || { echo ABORT; exit 1; }
echo "demo172_index_sha=$(sha256sum index.html)"
PORT=""; for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else PORT=$p; echo "port $p FREE_SELECTED"; break; fi; done
echo "$PORT" > /tmp/nf-ee1756-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf-ee1756-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo172&HARNESS=cdp_test3.mjs&PORT=$PORT")
echo "HTTP:$CODE"; grep -i '^Location:' "$HDRS"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}'); echo "QUEUE_URL:$QUEUE"; echo "$QUEUE" > /tmp/nf-ee1756-queue.txt
for i in $(seq 1 30); do sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  QID=$(echo "$QJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || true)
  echo "poll $i queue_id=$QID executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN QUEUE_ID:$QID"; echo "$BN" > /tmp/nf-ee1756-build.txt; break; fi
done
echo "=== TRIGGER DONE ==="
