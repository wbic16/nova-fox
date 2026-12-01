#!/bin/bash
set +e
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf "%s" "$RAW" | grep "builders_api_token:" | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d '"'"'"' \r')
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
BASE=http://100.88.154.1:8080
BN=$(cat /tmp/nf-pillar102-build.txt)
echo "POLLING_BUILD:$BN"
for i in $(seq 1 120); do
  J=$(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 15
done
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('FINAL number',d.get('number'),'building',d.get('building'),'result',d.get('result'),'duration_ms',d.get('duration'))"
echo "--- params ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []: print(p.get('name'),p.get('value'))
"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf-pillar102-console.txt 2>/dev/null
echo "console_lines=$(wc -l < /tmp/nf-pillar102-console.txt) console_bytes=$(wc -c < /tmp/nf-pillar102-console.txt)"
echo "--- E2E-SUMMARY ---"
grep -E "E2E-SUMMARY" /tmp/nf-pillar102-console.txt | tail -5
echo "--- FAIL lines ---"
grep -E "FAIL" /tmp/nf-pillar102-console.txt; echo "fail_grep_exit=$?"
echo "--- tail ---"
tail -30 /tmp/nf-pillar102-console.txt
echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
