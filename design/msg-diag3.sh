#!/bin/bash
TOKEN=$(cat ~/msg-probe/token.txt)
TS=$(date +%s%3N)
echo "== real geo line insert with the probe token =="
curl -s -w '\ninsert: %{http_code}\n' --max-time 15 -X POST \
  -H "Authorization: Bearer $TOKEN" -H "Origin: https://fox.phext.io" \
  --data-binary "geo|ashfall|30,16,30|0|probe-msg-geo|$TS" \
  'https://phext.tech/api/v2/insert?p=nova-phox-world&c=1.1.1/1.1.9/1.1.1'
echo "== scroll now =="
curl -s --max-time 15 'https://phext.tech/api/v2/select?p=nova-phox-world&c=1.1.1/1.1.9/1.1.1'
echo "== writeHeaders + flush call sites =="
cd ~/nf-env/areas/demo43/engine/integration
grep -n "writeHeaders" game3.js | head -6
grep -n "backendFlush()" game3.js | head -8
grep -n "setInterval" game3.js | head -8
