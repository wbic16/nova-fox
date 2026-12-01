#!/bin/bash
set -u
TOKEN=$(sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt)
BASE="http://100.88.154.1:8080"
echo "token_length=${#TOKEN}"
curl -s -u "builders:$TOKEN" "$BASE/api/json?tree=jobs[name]" | python3 -c "import json,sys; [print(j['name']) for j in json.load(sys.stdin)['jobs']]" | grep -E "p2dig|demo43|p3|p4|s1|s3" 
echo ---P2DIG-PROBE-CONFIG---
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e-p2dig-probe/config.xml" | head -80
