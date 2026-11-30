#!/bin/bash
# runs ON awsbox: deploy the giveaway gateway build
set -e
cd ~/nova-phox
echo "== backup =="
cp -a gateway.py gateway.py.bak-ee1403-giveaway
ls -la gateway.py.bak-ee1403-giveaway
echo "== install new gateway.py =="
cat > gateway.py.new < /tmp/gateway-new.py
python3 -m py_compile gateway.py.new && echo "py_compile OK"
mv gateway.py.new gateway.py
sha256sum gateway.py
echo "== pre-flight: scratch instance on 18944 with the live env =="
set -a; . ./gateway.env; set +a
NP_PORT=18944 nohup python3 gateway.py > /tmp/gw-preflight.log 2>&1 &
PF=$!
sleep 2
curl -s http://127.0.0.1:18944/api/v2/health; echo
curl -s http://127.0.0.1:18944/api/v2/giveaway/state; echo
kill $PF 2>/dev/null || true
echo "== env: giveaway config (append only if absent) =="
grep -q "^NP_GIVEAWAY_APPROVAL_EMAIL=<will-account-email, set server-side>
NP_GIVEAWAY_APPROVAL_EMAIL=<will-account-email, set server-side>
NP_GIVEAWAY_MAIL_MODE=mx
NP_GIVEAWAY_CAP=100
ENV
grep "^NP_GIVEAWAY_" gateway.env | sed 's/=.*EMAIL.*/=<set>/'
echo "== restart service =="
systemctl --user restart nova-phox-api.service
sleep 2
systemctl --user is-active nova-phox-api.service
echo "== checks =="
curl -s http://127.0.0.1:18942/api/v2/health; echo
curl -s -o /dev/null -w "xfactor-noauth:%{http_code}\n" -X POST http://127.0.0.1:18942/api/v2/xfactor -d '{}'
curl -s http://127.0.0.1:18942/api/v2/giveaway/state; echo
curl -s http://127.0.0.1:18942/api/v2/giveaway/uptake; echo
curl -s -o /dev/null -w "page-onbox:%{http_code}\n" http://127.0.0.1:18942/api/v2/giveaway
curl -s -o /dev/null -w "page-public:%{http_code}\n" https://phext.tech/api/v2/giveaway
curl -s -o /dev/null -w "state-public:%{http_code}\n" https://phext.tech/api/v2/giveaway/state
sha256sum gateway.py
