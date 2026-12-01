#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
echo "--- queue ---"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
items=d.get('items',[])
print('queue_count',len(items))
for i in items:
  print('queue_id',i.get('id'),'task',(i.get('task') or {}).get('name'),'why',i.get('why'))
  for a in i.get('actions',[]) or []:
    for p in a.get('parameters',[]) or []:
      print('  param',p.get('name'),p.get('value'))
"
echo "--- executors ---"
curl -s -u "builders:$TOKEN" "$BASE/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'),'totalExecutors',d.get('totalExecutors'))"
echo "--- job state ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=builds[number,building,result],lastBuild[number,building,result],inQueue" | python3 -c "
import sys,json
d=json.load(sys.stdin)
print('inQueue',d.get('inQueue'))
print('lastBuild',(d.get('lastBuild') or {}))
for b in d.get('builds',[])[:6]: print(b)
"
for n in $(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json?tree=builds[number]" | python3 -c "import sys,json; print(' '.join(str(b['number']) for b in json.load(sys.stdin).get('builds',[])[:6]))" 2>/dev/null); do
  echo "build $n:"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json?tree=building,result,actions[parameters[name,value]]" | python3 -c "
import sys,json
d=json.load(sys.stdin)
print(' building',d.get('building'),'result',d.get('result'))
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []:
    print('  ',p.get('name'),p.get('value'))
"
done
echo "--- port 9561 ---"
ss -ltn | grep 9561 && echo "PORT_9561_BUSY" || echo "PORT_9561_FREE"
