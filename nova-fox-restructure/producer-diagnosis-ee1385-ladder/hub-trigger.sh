#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
echo "queue_before:"; curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print(len(json.load(sys.stdin).get('items',[])))"
echo "lastBuild:"; curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('number'), d.get('building'), d.get('result'))"
ss -tln 2>/dev/null | grep -E ":9548" && echo "PORT 9548 BUSY" || echo "PORT 9548 free"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber', json.load(sys.stdin).get('nextBuildNumber'))" > /tmp/nf1385/next.txt; cat /tmp/nf1385/next.txt
RESP=$(curl -s -i -u "builders:$TOKEN" -X POST "http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters?TREE=builds/demo77&HARNESS=cdp_test3.mjs&PORT=9548" 2>/dev/null)
echo "$RESP" | head -15
echo "$RESP" | grep -i "^Location:" | sed 's/.*queue\/item\///;s/\///' | head -1 > /tmp/nf1385/queue.txt; echo "queue_item=$(cat /tmp/nf1385/queue.txt)"
