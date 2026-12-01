#!/bin/bash
set -e
A=~/nf-env/areas/demo33
python3 ~/demo33-fix-battle2.py $A/engine/integration/game3.js
python3 ~/demo33-fix-battle2.py $A/builds/demo34/game3.js
cp ~/probe-1034.mjs $A/engine/integration/probe-1034.mjs
cp ~/probe-1034.mjs $A/builds/demo34/probe-1034.mjs
cd $A/builds/demo34 && python3 build3.py 2>&1 | tail -2
rsync -a --delete $A/builds/demo34/ ~/nf-repo/builds/demo34/
diff -q $A/engine/integration/game3.js $A/builds/demo34/game3.js && echo TREES-MATCH
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
curl -s -o /dev/null -w 'trigger http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34-probe/build
