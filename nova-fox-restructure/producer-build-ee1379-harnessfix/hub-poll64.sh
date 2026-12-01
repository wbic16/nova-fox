#!/bin/bash
set +e
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
BN=64
for i in $(seq 1 120); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json")
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building', d.get('building'), 'result', d.get('result'), 'dur_ms', d.get('duration'))" 2>/dev/null || echo "api parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then break; fi
  sleep 20
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1379-console64.txt
echo "console_bytes=$(wc -c < /tmp/nf1379-console64.txt)"
echo "--- summary lines ---"
grep -E "passed|failed" /tmp/nf1379-console64.txt | tail -5
echo "--- FAIL lines ---"
grep -E "^FAIL|FAIL " /tmp/nf1379-console64.txt | head -30
echo "--- touch section ---"
grep -n -i "touch" /tmp/nf1379-console64.txt | head -60
