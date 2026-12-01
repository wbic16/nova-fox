#!/bin/bash
set +e
echo "=== CONSUMER EE1651 E2E POLL ==="
BN=$(cat /tmp/nf-ee1651-build.txt); echo "BUILD_NUMBER=$BN"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '\r')
for i in $(seq 1 100); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json")
  RES=$(echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('building'), d.get('result'), d.get('duration'))" 2>/dev/null)
  echo "poll $i building/result/duration: $RES"
  case "$RES" in "False "*) break;; esac
  sleep 20
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e$BN-console.txt
echo "console_bytes=$(wc -c < /tmp/e2e$BN-console.txt)"
grep -E "E2E-SUMMARY" /tmp/e2e$BN-console.txt
echo "--- failure-name lines ---"
grep -E "^FAIL|not ok" /tmp/e2e$BN-console.txt | head -30
echo "--- dance lines ---"
grep -in "dance" /tmp/e2e$BN-console.txt | head -10
echo "=== POLL DONE ==="
