#!/bin/bash
set +e
TOKEN=$(sudo grep "builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(grep "builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r'); fi
if [ -z "${TOKEN:-}" ]; then echo "TOKEN_EMPTY"; exit 2; fi
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
echo "--- queue ---"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
items=d.get('items',[])
print('queue_count',len(items))
for i in items: print('queue_id',i.get('id'),'task',(i.get('task') or {}).get('name'),'why',i.get('why'))
"
echo "--- executors ---"
curl -s -u "builders:$TOKEN" "$BASE/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'),'totalExecutors',d.get('totalExecutors'))"
echo "--- job api ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" -o /tmp/job1447.json -w "HTTP:%{http_code}\n"
python3 -c "
import json
d=json.load(open('/tmp/job1447.json'))
print('inQueue',d.get('inQueue'))
print('lastBuild',(d.get('lastBuild') or {}).get('number'))
print('lastCompletedBuild',(d.get('lastCompletedBuild') or {}).get('number'))
print('nextBuildNumber',d.get('nextBuildNumber'))
"
echo "--- last 6 builds ---"
for n in $(python3 -c "import json; d=json.load(open('/tmp/job1447.json')); print(' '.join(str(b['number']) for b in d.get('builds',[])[:6]))"); do
  echo "build $n:"
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json" | python3 -c "
import sys,json
d=json.load(sys.stdin)
print(' building',d.get('building'),'result',d.get('result'))
for a in d.get('actions',[]):
  for p in a.get('parameters',[]) or []: print('  ',p.get('name'),p.get('value'))
"
done
echo "--- port scan 9574-9590 ---"
for p in 9574 9575 9576 9577 9578 9579 9580 9581 9582 9583 9584 9585 9586 9587 9588 9589 9590; do
  if ss -ltn | grep -q ":$p "; then echo "PORT_${p}_BUSY"; else echo "PORT_${p}_FREE"; fi
done
