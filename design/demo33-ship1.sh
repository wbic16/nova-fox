#!/bin/bash
set -e
A=~/nf-env/areas/demo33
cp ~/SCROLL-REGISTRY.md ~/FEATURE-STATUS.md $A/docs/
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "SHIP EE: $EE"
for T in $A/engine/integration $A/builds/demo34; do
  sed -i "s/NF_SHIP_EE:1037/NF_SHIP_EE:$EE/" $T/game3.js
  echo "$T token count: $(grep -o "NF_SHIP_EE:$EE" $T/game3.js | wc -l), old left: $(grep -c 'NF_SHIP_EE:1037' $T/game3.js || true)"
done
echo "$EE" > ~/demo34-ship-ee.txt
cd $A/builds/demo34 && python3 build3.py --lite 2>&1 | tail -4
node test3.mjs 2>&1 | tail -2
rsync -a --delete $A/engine/integration/ ~/nf-repo/engine/integration/
rsync -a --delete $A/builds/demo34/ ~/nf-repo/builds/demo34/
cp $A/docs/SCROLL-REGISTRY.md $A/docs/FEATURE-STATUS.md ~/nf-repo/docs/
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
curl -s -o /dev/null -w 'probe trigger http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34-probe/build
curl -s -o /dev/null -w 'full trigger http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34/buildWithParameters
curl -s -o /dev/null -w 'lite trigger http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34-lite/build
sha256sum $A/builds/demo34/index.html $A/builds/demo34/lite.html | awk '{print $1, $2}'
ls $A/builds/demo34/assets/
