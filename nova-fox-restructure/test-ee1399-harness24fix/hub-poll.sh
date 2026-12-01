#!/bin/bash
set +e
TOKEN=$(sudo grep "builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r')
BN=$(cat /tmp/nf1399-build.txt)
echo "POLLING_BUILD:$BN"
for i in $(seq 1 120); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'duration',d.get('duration'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 15
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('FINAL number',d.get('number'),'building',d.get('building'),'result',d.get('result'),'duration_ms',d.get('duration'),'timestamp',d.get('timestamp'))"
echo "--- params ---"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []: print(p.get('name'),p.get('value'))
"
echo "--- console ---"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1399-console.txt 2>/dev/null
wc -l /tmp/nf1399-console.txt; wc -c /tmp/nf1399-console.txt
cp /tmp/nf1399-console.txt /tmp/nf1399-console-copy.txt
echo "--- E2E-SUMMARY ---"
grep -E "E2E-SUMMARY" /tmp/nf1399-console.txt | tail -10
echo "--- FAIL lines ---"
grep -E "FAIL" /tmp/nf1399-console.txt; echo "fail_grep_exit=$?"
echo "--- #24 leg ---"
grep -n "contact noise" /tmp/nf1399-console.txt; echo "leg_grep_exit=$?"
grep -n "feedback #24" /tmp/nf1399-console.txt
grep -n "damage source" /tmp/nf1399-console.txt
echo "--- touch crossing ---"
grep -n "touch tests cross" /tmp/nf1399-console.txt; echo "cross_grep_exit=$?"
grep -n "touch:" /tmp/nf1399-console.txt
echo "--- touchSnap lines (first 30) ---"
grep -n "touchSnap" /tmp/nf1399-console.txt | head -30; echo "touchSnap_count:$(grep -c touchSnap /tmp/nf1399-console.txt)"
echo "--- tail ---"
tail -40 /tmp/nf1399-console.txt
