#!/bin/bash
set +e
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | grep '^builders_api_token:' | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '[:space:]')
BN=$(cat /tmp/nf-ee1698-build.txt); echo "BUILD_NUMBER=$BN"
for i in $(seq 1 80); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json")
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'dur',d.get('duration'))" 2>/dev/null || echo "poll $i parse-fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  [ "$B" = "False" ] && break
  sleep 15
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e-ee1698-console.txt
echo "console_bytes=$(wc -c < /tmp/e2e-ee1698-console.txt)"
grep -a "E2E-SUMMARY" /tmp/e2e-ee1698-console.txt | tail -3
echo "FAIL_LINES:"; grep -a "^FAIL\|FAIL " /tmp/e2e-ee1698-console.txt | head -10
echo "DIAG_SUMMARY:"; grep -a "DIAG-SUMMARY" /tmp/e2e-ee1698-console.txt
echo "DIAG_SAMPLE_COUNT=$(grep -ac 'DIAG-SAMPLE' /tmp/e2e-ee1698-console.txt)"
echo "=== POLL DONE ==="
