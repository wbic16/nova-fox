#!/bin/bash
set -e
A=~/nf-env/areas/demo33
cp ~/probe-1034.mjs $A/engine/integration/probe-1034.mjs
cp ~/probe-1034.mjs $A/builds/demo34/probe-1034.mjs
cp ~/probe-1034.mjs ~/nf-repo/builds/demo34/probe-1034.mjs
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
curl -s -o /dev/null -w 'trigger http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34-probe/build
