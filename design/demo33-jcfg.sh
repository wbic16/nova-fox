#!/bin/bash
set -e
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
[ -n "$TOKEN" ] || { echo TOKEN_EMPTY; exit 2; }
BASE=http://100.88.154.1:8080
mkdir -p ~/demo34-jcfg
for job in nova-fox-e2e-demo31-probe nova-fox-e2e-demo31 nova-fox-e2e-demo30-lite; do
  code=$(curl -s -o ~/demo34-jcfg/$job.xml -w '%{http_code}' -u "builders:$TOKEN" "$BASE/job/$job/config.xml")
  echo "$job -> $code $(wc -c < ~/demo34-jcfg/$job.xml) bytes"
done
echo === probe31 command ===
grep -A12 '<command>' ~/demo34-jcfg/nova-fox-e2e-demo31-probe.xml | head -16
echo === demo31 full command ===
grep -A12 '<command>' ~/demo34-jcfg/nova-fox-e2e-demo31.xml | head -16
echo === demo30 lite command ===
grep -A12 '<command>' ~/demo34-jcfg/nova-fox-e2e-demo30-lite.xml | head -16
