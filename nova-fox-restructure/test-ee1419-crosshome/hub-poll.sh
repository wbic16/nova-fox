#!/bin/bash
set +e
TOKEN=$(sudo grep "builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r')
BN=$(cat /tmp/nf1419-build.txt)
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
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1419-console.txt 2>/dev/null
wc -l /tmp/nf1419-console.txt; wc -c /tmp/nf1419-console.txt
echo "--- E2E-SUMMARY ---"
grep -E "E2E-SUMMARY" /tmp/nf1419-console.txt | tail -10
echo "--- FAIL lines ---"
grep -E "FAIL" /tmp/nf1419-console.txt; echo "fail_grep_exit=$?"
echo "--- crossHomeToNova attempt lines (all) ---"
grep -n "crossHomeToNova attempt" /tmp/nf1419-console.txt; echo "attempt_grep_exit=$?"
echo "--- crossHomeToNova all lines ---"
grep -n "crossHomeToNova" /tmp/nf1419-console.txt; echo "crosshome_grep_exit=$?"
echo "crosshome_start_count:$(grep -c 'crossHomeToNova attempt [0-9]* start:' /tmp/nf1419-console.txt)"
echo "crosshome_exit_count:$(grep -c 'crossHomeToNova attempt [0-9]* exit crossed=' /tmp/nf1419-console.txt)"
echo "crosshome_failed_count:$(grep -c 'crossHomeToNova attempt [0-9]* failed; retrying' /tmp/nf1419-console.txt)"
echo "--- crossHome exit lines verbatim ---"
grep -E "crossHomeToNova attempt [0-9]+ exit" /tmp/nf1419-console.txt
echo "--- tail ---"
tail -40 /tmp/nf1419-console.txt
