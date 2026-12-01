#!/bin/bash
set -u
TOKEN=$(sudo -n grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
BASE=http://100.88.154.1:8080
for i in $(seq 1 110); do
  J=$(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/54/api/json?tree=building,result" 2>/dev/null)
  B=$(echo "$J" | python3 -c "import sys,json;d=json.load(sys.stdin);print(d.get('building'),d.get('result'))" 2>/dev/null || echo "parse-fail")
  echo "poll $i: $B"
  case "$B" in "False "*) break;; "False "?*) break;; esac
  if echo "$B" | grep -q "^False"; then break; fi
  sleep 5
done
echo "=== final ==="
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/54/api/json?tree=building,result,duration" | python3 -m json.tool
echo "=== console tail / summary ==="
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/54/consoleText" > /tmp/nf1352-54-console.txt
wc -l /tmp/nf1352-54-console.txt
grep -n "E2E-SUMMARY" /tmp/nf1352-54-console.txt
grep -n -iE "^FAIL|FAIL:" /tmp/nf1352-54-console.txt | head -60
tail -30 /tmp/nf1352-54-console.txt
