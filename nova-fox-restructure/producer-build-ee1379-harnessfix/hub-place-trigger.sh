#!/bin/bash
set +e
SRC=~/nf-harnessfix/builds/demo73
DST=~/nf-repo/builds/demo76
if [ -e "$DST" ]; then echo "DST EXISTS - ABORT"; exit 1; fi
cp -a "$SRC" "$DST"
diff -rq "$SRC" "$DST" && echo "COPY_BYTE_IDENTICAL"
sha256sum "$SRC/cdp_test3.mjs" "$DST/cdp_test3.mjs"
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "token_present=$([ -n "$TOKEN" ] && echo yes || echo no)"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items', len(d.get('items',[])))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild', d.get('number'), d.get('result'), 'building', d.get('building'))"
PORT=9536
ss -ltn 2>/dev/null | grep -w $PORT && echo "PORT $PORT BUSY" || echo "PORT $PORT free"
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf1379-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds%2Fdemo76&PORT=$PORT")
echo "HTTP:$CODE"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
echo "$QUEUE" > /tmp/nf1379-queue.txt
for i in $(seq 1 40); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  echo "poll $i executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf1379-build.txt; break; fi
done
