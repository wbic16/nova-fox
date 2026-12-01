#!/bin/bash
set +e
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
echo "--- job param definitions ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=property" | python3 -c "
import sys,json
d=json.load(sys.stdin)
for p in d.get('property',[]):
  for pd in p.get('parameterDefinitions',[]) or []:
    print('param', pd.get('name'), 'default', pd.get('defaultParameterValue'))
" 2>&1
echo "--- queue ---"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
items=d.get('items',[])
print('queue_count',len(items))
for i in items:
  print('queue_id',i.get('id'),'task',i.get('task',{}).get('name'),'params',i.get('actions'))
" 2>&1
echo "--- recent builds ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=builds[number,building,result,url]" | python3 -c "
import sys,json
d=json.load(sys.stdin)
for b in d.get('builds',[])[:8]:
  print(b.get('number'), 'building',b.get('building'),'result',b.get('result'))
" 2>&1
echo "--- check demo74 in recent builds params ---"
for n in $(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=builds[number]" | python3 -c "import sys,json; print(' '.join(str(b['number']) for b in json.load(sys.stdin).get('builds',[])[:5]))" 2>/dev/null); do
  echo "build $n:"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json?tree=building,result,actions[parameters[name,value]]" | python3 -c "
import sys,json
d=json.load(sys.stdin)
print(' building',d.get('building'),'result',d.get('result'))
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []:
    print('  ',p.get('name'),p.get('value'))
" 2>&1
done
curl -s -u "builders:$TOKEN" "$BASE/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'),'totalExecutors',d.get('totalExecutors'))" 2>&1
