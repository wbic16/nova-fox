#!/bin/bash
set +e
echo "=== JENKINS 129 CONSOLE ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'api_token' | head -1 | cut -d: -f2 | tr -d '[:space:]')
BN=$(cat /tmp/nf-ee1638-build.txt); echo "BUILD=$BN"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e129-console.txt
echo "console_bytes=$(wc -c < /tmp/e2e129-console.txt)"
grep -E "E2E-SUMMARY" /tmp/e2e129-console.txt
echo "--- FAIL lines ---"
grep -E "FAIL" /tmp/e2e129-console.txt | head -30
echo "--- timeout lines near failures ---"
grep -n "timeout waiting" /tmp/e2e129-console.txt | head -10
echo "--- tail ---"
tail -15 /tmp/e2e129-console.txt
echo "=== CONSOLE DONE ==="
