#!/bin/bash
set +e
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
BN=56
for i in $(seq 1 80); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'duration',d.get('duration'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 15
done
echo "--- console summary ---"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1358-56-console.txt 2>/dev/null
wc -l /tmp/nf1358-56-console.txt
grep -E "E2E-SUMMARY" /tmp/nf1358-56-console.txt | tail -5
echo "--- FAIL lines ---"
grep -E "FAIL|not ok" /tmp/nf1358-56-console.txt | head -100; echo "fail_grep_exit=$?"
echo "--- head params ---"
head -30 /tmp/nf1358-56-console.txt
