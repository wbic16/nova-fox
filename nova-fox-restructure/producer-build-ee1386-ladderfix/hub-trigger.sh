#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
[ -n "$TOKEN" ] || { echo "NO TOKEN - ABORT"; exit 1; }
BASE="http://100.88.154.1:8080"
echo "queue_before:"; curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "import sys,json; print(len(json.load(sys.stdin).get('items',[])))"
echo "lastBuild:"; curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('number'), d.get('building'), d.get('result'))"
echo "nextBuildNumber:"; curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print(json.load(sys.stdin).get('nextBuildNumber'))"
PORT=""
for p in 9549 9550 9551 9552; do
  if ss -tln 2>/dev/null | grep -q ":$p "; then echo "PORT $p busy"; else PORT=$p; echo "PORT $p free"; break; fi
done
[ -n "$PORT" ] || { echo "NO FREE PORT - ABORT"; exit 1; }
echo "CHOSEN_PORT=$PORT" > /tmp/nf1386-port.txt; cat /tmp/nf1386-port.txt
HDRS=$(mktemp)
CODE=$(curl -s -o /tmp/nf1386-trigger-body.txt -D "$HDRS" -w "%{http_code}" -u "builders:$TOKEN" -X POST "$BASE/job/nova-fox-e2e/buildWithParameters?TREE=..%2Fnf-ladderfix%2Fbuilds%2Fdemo77&HARNESS=cdp_test3.mjs&PORT=$PORT")
echo "HTTP:$CODE"
QUEUE=$(grep -i '^Location:' "$HDRS" | tr -d '\r' | awk '{print $2}')
echo "QUEUE_URL:$QUEUE"
echo "$QUEUE" > /tmp/nf1386-queue.txt
for i in $(seq 1 40); do
  sleep 3
  QJ=$(curl -s -u "builders:$TOKEN" "${QUEUE}api/json" 2>/dev/null)
  BN=$(echo "$QJ" | python3 -c "import sys,json; d=json.load(sys.stdin); e=d.get('executable'); print(e.get('number') if e else '')" 2>/dev/null || true)
  echo "poll $i executable=${BN:-none}"
  if [ -n "${BN:-}" ]; then echo "BUILD_NUMBER:$BN"; echo "$BN" > /tmp/nf1386-build.txt; break; fi
done
echo "=== TRIGGER DONE ==="
