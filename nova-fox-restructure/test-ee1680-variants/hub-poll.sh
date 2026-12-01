#!/bin/bash
set -u
BN=$(cat /tmp/nf-t1680-build.txt 2>/dev/null || true)
if [ -z "$BN" ]; then echo "NO_BUILD_NUMBER_FILE"; exit 2; fi
echo "BUILD_NUMBER:$BN"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf "%s" "$RAW" | grep "builders_api_token:" | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d '"'"'"' \r')
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
BASE=http://100.88.154.1:8080
for i in $(seq 1 60); do
  BJ=$(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  STATE=$(echo "$BJ" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('building'), d.get('result'), d.get('duration'))" 2>/dev/null || echo "parse_fail")
  echo "poll $i building/result/duration: $STATE"
  BUILDING=$(echo "$BJ" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null || echo "?")
  if [ "$BUILDING" = "False" ]; then break; fi
  sleep 15
done
echo "--- final api ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
print('number', d.get('number'))
print('result', d.get('result'))
print('building', d.get('building'))
print('duration_ms', d.get('duration'))
print('url', d.get('url'))
for a in d.get('actions',[]):
  if a and a.get('parameters'):
    for p in a['parameters']: print('param', p.get('name'), '=', p.get('value'))
"
echo "--- console summary ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf-t1680-console.txt
wc -l /tmp/nf-t1680-console.txt
echo "--- E2E-SUMMARY lines ---"
grep -n "E2E-SUMMARY" /tmp/nf-t1680-console.txt || echo "no E2E-SUMMARY lines"
echo "--- FAIL lines ---"
grep -n "FAIL" /tmp/nf-t1680-console.txt || echo "no FAIL lines"
echo "--- tail 40 ---"
tail -40 /tmp/nf-t1680-console.txt
