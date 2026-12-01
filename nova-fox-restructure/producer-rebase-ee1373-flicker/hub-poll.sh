#!/bin/bash
set +e
TK=$(sudo awk -F: '/^builders_api_token:/{gsub(/^[ \t]+/,"",$2); print $2}' /root/ldap-credentials.txt 2>/dev/null | head -1)
BN=$(cat /tmp/nf1373-build.txt)
echo "BN=$BN"
for i in $(seq 1 90); do
  J=$(curl -s -u "builders:$TK" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'duration',d.get('duration'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 15
done
curl -s -u "builders:$TK" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1373-console.txt 2>/dev/null
wc -l /tmp/nf1373-console.txt
grep -E "E2E-SUMMARY" /tmp/nf1373-console.txt | tail -5
echo "--- FAIL lines ---"
grep -E "FAIL|not ok" /tmp/nf1373-console.txt | head -100; echo "fail_grep_exit=$?"
