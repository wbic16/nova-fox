#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" > /tmp/job1366.json; echo "job_http_size=$(wc -c < /tmp/job1366.json)"
python3 -c "
import json
d=json.load(open('/tmp/job1366.json'))
print('name',d.get('name'))
print('builds',[(b.get('number')) for b in d.get('builds',[])[:8]])
print('lastBuild', (d.get('lastBuild') or {}).get('number'))
print('inQueue', d.get('inQueue'))
for p in d.get('property',[]):
  pds=p.get('parameterDefinitions')
  if pds:
    for pd in pds: print('param',pd.get('name'),'default',(pd.get('defaultParameterValue') or {}).get('value'))
"
for n in 57 58 59 60; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json" > /tmp/b1366.json 2>/dev/null
  if [ -s /tmp/b1366.json ]; then python3 -c "
import json,sys
try:
  d=json.load(open('/tmp/b1366.json'))
  print('build',d.get('number'),'building',d.get('building'),'result',d.get('result'))
  for a in d.get('actions',[]):
    for p in a.get('parameters',[]) or []: print('  ',p.get('name'),p.get('value'))
except Exception as e: print('build $n parse',e)
" ; fi
done
