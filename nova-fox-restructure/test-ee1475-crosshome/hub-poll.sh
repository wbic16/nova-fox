#!/bin/bash
set +e
TOKEN=$(sudo grep "builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r')
BN=$(cat /tmp/nf1475-build.txt)
echo "POLLING_BUILD:$BN"
for i in $(seq 1 120); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 15
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('FINAL number',d.get('number'),'building',d.get('building'),'result',d.get('result'),'duration_ms',d.get('duration'))"
echo "--- params ---"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []: print(p.get('name'),p.get('value'))
"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1475-console.txt 2>/dev/null
echo "console_lines=$(wc -l < /tmp/nf1475-console.txt) console_bytes=$(wc -c < /tmp/nf1475-console.txt)"
echo "--- E2E-SUMMARY ---"
grep -E "E2E-SUMMARY" /tmp/nf1475-console.txt | tail -5
echo "--- FAIL lines ---"
grep -E "FAIL" /tmp/nf1475-console.txt; echo "fail_grep_exit=$?"
echo "--- crossHomeToNova ALL lines verbatim ---"
grep -n "crossHomeToNova" /tmp/nf1475-console.txt; echo "grep_exit=$?"
echo "counts start=$(grep -c 'crossHomeToNova attempt [0-9]* start:' /tmp/nf1475-console.txt) posttune=$(grep -c 'crossHomeToNova attempt [0-9]* posttune:' /tmp/nf1475-console.txt) midpoll=$(grep -c 'crossHomeToNova attempt [0-9]* midpoll:' /tmp/nf1475-console.txt) exit=$(grep -c 'crossHomeToNova attempt [0-9]* exit crossed=' /tmp/nf1475-console.txt) failed=$(grep -c 'crossHomeToNova attempt [0-9]* failed; retrying' /tmp/nf1475-console.txt)"
echo "--- console-close diagnostic lines ---"
grep -n "crossHome" /tmp/nf1475-console.txt | head -100
grep -n "console" /tmp/nf1475-console.txt | head -100
echo "--- tail ---"
tail -30 /tmp/nf1475-console.txt
