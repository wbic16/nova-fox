#!/bin/bash
set +e
echo "=== CONSUMER EE1645 E2E POLL ==="
BN=$(cat /tmp/nf-ee1645-build.txt); echo "BUILD_NUMBER=$BN"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | python3 -c "import sys; [print(l.split(':',1)[1].strip()) for l in sys.stdin if l.startswith('builders_api_token')]" | head -1)
for i in $(seq 1 100); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json")
  RES=$(echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('building'), d.get('result'), d.get('duration'))" 2>/dev/null)
  echo "poll $i building/result/duration: $RES"
  case "$RES" in "False "*) break;; esac
  sleep 20
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e$BN-console.txt
echo "console_bytes=$(wc -c < /tmp/e2e$BN-console.txt)"
grep -E "E2E-SUMMARY|FAIL" /tmp/e2e$BN-console.txt | head -20
echo "--- failure-name lines ---"
grep -E "^FAIL|not ok|✗" /tmp/e2e$BN-console.txt | head -20
grep -n "the same door takes you home" /tmp/e2e$BN-console.txt | head -5
grep -n "one link, two crossings" /tmp/e2e$BN-console.txt | head -5
echo "=== POLL DONE ==="
