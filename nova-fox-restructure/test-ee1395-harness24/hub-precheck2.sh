#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
echo "--- job api raw head ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" -o /tmp/job1395.json -w "HTTP:%{http_code}\n"
python3 -c "
import json
d=json.load(open('/tmp/job1395.json'))
print('inQueue',d.get('inQueue'))
lb=d.get('lastBuild') or {}
print('lastBuild',lb.get('number'))
print('lastCompletedBuild',(d.get('lastCompletedBuild') or {}).get('number'))
print('nextBuildNumber',d.get('nextBuildNumber'))
"
echo "--- last 6 builds ---"
for n in $(python3 -c "import json; d=json.load(open('/tmp/job1395.json')); print(' '.join(str(b['number']) for b in d.get('builds',[])[:6]))"); do
  echo "build $n:"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
print(' building',d.get('building'),'result',d.get('result'))
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []:
    print('  ',p.get('name'),p.get('value'))
"
done
