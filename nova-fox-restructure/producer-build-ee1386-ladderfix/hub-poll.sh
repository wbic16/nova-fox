#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
BN=68
for i in $(seq 1 80); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'duration',d.get('duration'))" 2>/dev/null || echo "poll $i not-ready"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 20
done
mkdir -p /tmp/nf1386
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1386/console-68.txt 2>/dev/null
echo "--- E2E-SUMMARY ---"; grep -E "E2E-SUMMARY" /tmp/nf1386/console-68.txt | tail -2
echo "--- E2E-BEGIN ---"; grep -E "E2E-BEGIN" /tmp/nf1386/console-68.txt | head -2
echo "--- ladder lines #68 ---"; grep -E "ladder:" /tmp/nf1386/console-68.txt
echo "--- all FAIL #68 ---"; grep -E "FAIL" /tmp/nf1386/console-68.txt
echo "=== POLL DONE ==="
