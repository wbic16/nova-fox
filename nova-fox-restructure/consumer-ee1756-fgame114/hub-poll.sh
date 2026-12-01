#!/bin/bash
set +e
TOKEN=$( { cat /root/ldap-credentials.txt 2>/dev/null || sudo -n cat /root/ldap-credentials.txt 2>/dev/null; } | awk -F: '/^builders_api_token:/{v=$2; gsub(/^[ \t]+|[ \t]+$/,"",v); print v}' )
BN=$(cat /tmp/nf-ee1756-build.txt); echo "BUILD_NUMBER=$BN"
for i in $(seq 1 80); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json")
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'dur',d.get('duration'))" 2>/dev/null || echo "poll $i parse-fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  [ "$B" = "False" ] && break
  sleep 15
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e-ee1756-console.txt
echo "console_bytes=$(wc -c < /tmp/e2e-ee1756-console.txt)"
grep -a "E2E-SUMMARY" /tmp/e2e-ee1756-console.txt | tail -3
echo "FAIL_LINES:"; grep -a "FAIL" /tmp/e2e-ee1756-console.txt | head -10
tail -3 /tmp/e2e-ee1756-console.txt
echo "=== POLL DONE ==="
