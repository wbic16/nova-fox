#!/bin/bash
set +e
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed -E 's/^builders_api_token:[[:space:]]*//' | tr -d ' \r\n')
echo "TOKEN_LEN=${#TOKEN}"
BASE=http://100.88.154.1:8080
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" -o /tmp/j.json -w "HTTP:%{http_code}\n"
python3 - << 'PY'
import json
d=json.load(open('/tmp/j.json'))
for k in ('name','nextBuildNumber'):
    print(k, d.get(k))
for k in ('lastBuild','lastSuccessfulBuild','lastFailedBuild','lastCompletedBuild'):
    v=d.get(k) or {}
    print(k, v.get('number'), v.get('result') if 'result' in v else '', v)
PY
echo "---119 api---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/119/api/json" -o /tmp/j119.json -w "HTTP:%{http_code}\n"
python3 -c "import json; d=json.load(open('/tmp/j119.json')); print({k:d.get(k) for k in ('number','result','building','duration','timestamp')})"
echo "---console triggers summary---"
grep -c "FAIL\|not ok" /tmp/nf-console-119.txt 2>/dev/null || true
grep -E "fox-vision|menu-gate" /tmp/nf-console-119.txt | head -20 || echo "no fox-vision/menu-gate strings"
grep "crossed=false" /tmp/nf-console-119.txt | head -20
