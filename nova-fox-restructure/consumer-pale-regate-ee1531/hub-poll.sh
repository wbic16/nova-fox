#!/bin/bash
set +e
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1)
if [ -z "$TOKEN" ]; then echo "TOKEN_EMPTY"; exit 2; fi
BASE=http://100.88.154.1:8080
BN=$(cat /tmp/nf-pale-build.txt 2>/dev/null); echo "BN=$BN"
for i in $(seq 1 90); do
  J=$(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('poll building',d.get('building'),'result',d.get('result'),'duration',d.get('duration'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 15
done
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('FINAL number',d.get('number'),'result',d.get('result'),'duration_ms',d.get('duration'))"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []: print('PARAM',p.get('name'),p.get('value'))
"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e-pale-console.txt 2>/dev/null
cp /tmp/e2e-pale-console.txt "/tmp/e2e${BN}-console.txt" 2>/dev/null
wc -l /tmp/e2e-pale-console.txt
grep -E "E2E-SUMMARY" /tmp/e2e-pale-console.txt | tail -5
echo "--- FAIL lines ---"
grep -E "FAIL|not ok" /tmp/e2e-pale-console.txt | head -100; echo "fail_grep_done"
