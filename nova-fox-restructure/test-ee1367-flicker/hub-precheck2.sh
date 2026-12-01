#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" > /tmp/job1367.json; echo "size=$(wc -c < /tmp/job1367.json)"
python3 -c "
import json
d=json.load(open('/tmp/job1367.json'))
print('name',d.get('name'))
print('inQueue',d.get('inQueue'))
print('lastBuild',(d.get('lastBuild') or {}).get('number'))
print('builds',[b.get('number') for b in d.get('builds',[])[:6]])
"
for n in 57 58 59; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json" > /tmp/b1367.json 2>/dev/null
  if [ -s /tmp/b1367.json ]; then python3 -c "
import json
try:
  d=json.load(open('/tmp/b1367.json'))
  print('build',d.get('number'),'building',d.get('building'),'result',d.get('result'))
  for a in d.get('actions',[]):
    for p in a.get('parameters',[]) or []: print('  ',p.get('name'),p.get('value'))
except Exception as e: print('parse',e)
"; fi
done
