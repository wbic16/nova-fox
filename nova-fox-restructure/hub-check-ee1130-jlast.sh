#!/bin/bash
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
BASE="http://100.88.154.1:8080"
for spec in nova-fox-e2e:25 nova-fox-e2e-p2dig-probe55:2 nova-fox-e2e-gdial-probe:1 nova-fox-e2e-t1place-probe:7 nova-fox-e2e-t3lite:1; do J=${spec%:*}; N=${spec#*:}; echo "--- $J #$N ---"; curl -s -u "builders:$TOKEN" "$BASE/job/$J/$N/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('number'), d.get('result'), 'building=',d.get('building'), 'ts=',d.get('timestamp'))" 2>&1; done
# also check t3lite last
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e-t3lite/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('t3lite lastBuild', d.get('lastBuild'))"
