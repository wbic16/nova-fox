#!/bin/bash
set +e
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/64/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building', d.get('building'), 'result', d.get('result'), 'dur_ms', d.get('duration'))"
if [ -s /tmp/nf1379-console64.txt ]; then echo "console_cached_bytes=$(wc -c < /tmp/nf1379-console64.txt)"; fi
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/64/consoleText" > /tmp/nf1379-console64.txt
echo "console_bytes=$(wc -c < /tmp/nf1379-console64.txt)"
grep -E "passed,|failed" /tmp/nf1379-console64.txt | tail -3
echo "--- FAIL ---"; grep -E "FAIL" /tmp/nf1379-console64.txt | head -30
echo "--- touch ---"; grep -n -i "touch" /tmp/nf1379-console64.txt | head -70
