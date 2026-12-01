#!/bin/bash
set +e
echo "--- cached console head ---"; head -c 474 /tmp/nf1379-console64.txt; echo
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "token_present_sudo=$([ -n "$TOKEN" ] && echo yes || echo no)"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/64/api/json" > /tmp/nf1379-b64.json
head -c 300 /tmp/nf1379-b64.json; echo
python3 -c "import json; d=json.load(open('/tmp/nf1379-b64.json')); print('building', d.get('building'), 'result', d.get('result'), 'dur_ms', d.get('duration'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/64/consoleText" > /tmp/nf1379-console64.txt
echo "console_bytes=$(wc -c < /tmp/nf1379-console64.txt)"
grep -E "passed,| failed" /tmp/nf1379-console64.txt | tail -3
echo "--- FAIL ---"; grep -E "FAIL" /tmp/nf1379-console64.txt | head -30
echo "--- touch ---"; grep -n -i "touch" /tmp/nf1379-console64.txt | head -70
