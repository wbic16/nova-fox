#!/bin/bash
set -u
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n')
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e-demo27/31/consoleText" > /tmp/demo43-e2e-31.log
echo "build31 console bytes: $(wc -c < /tmp/demo43-e2e-31.log)"
grep -E 'passed, [0-9]+ failed|Finished:' /tmp/demo43-e2e-31.log | tail -4
echo "=== jobs currently building ==="
for J in nova-fox-e2e nova-fox-e2e-demo27 nova-fox-e2e-demo43-probe; do
  R=$(curl -s -u "builders:$TOKEN" "$BASE/job/$J/api/json?tree=lastBuild[number,result,building]")
  echo "$J -> $R"
done
