#!/bin/bash
set +e
echo "=== CONSUMER EE1638 E2E POLL ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'api_token' | head -1 | cut -d: -f2 | tr -d '[:space:]')
BN=$(cat /tmp/nf-ee1638-build.txt); echo "BUILD=$BN"
for i in $(seq 1 45); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json")
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'duration_ms',d.get('duration'))" 2>&1
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  [ "$B" = "False" ] && break
  sleep 20
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e129-console.txt
echo "console_bytes=$(wc -c < /tmp/e2e129-console.txt)"
grep -E "E2E-SUMMARY|passed|failed" /tmp/e2e129-console.txt | tail -5
echo "--- FAIL lines ---"
grep -E "^FAIL|FAIL " /tmp/e2e129-console.txt | head -20
echo "=== POLL DONE ==="
