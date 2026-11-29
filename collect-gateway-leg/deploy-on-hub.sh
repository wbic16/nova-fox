#!/bin/bash
# Runs ON aletheia-core: pushes the new gateway.py to awsbox,
# backs up the prior deployed file beside it (timestamped),
# restarts the user service, and verifies health + the new route.
set -e
TS=$(date +%Y%m%dT%H%M%SZ)
echo "deploy stamp: $TS"
scp -o BatchMode=yes /tmp/np-gateway-new.py wbic16@100.78.221.38:/home/wbic16/nova-phox/gateway.py.new
ssh -o BatchMode=yes wbic16@100.78.221.38 "set -e; cp -a /home/wbic16/nova-phox/gateway.py /home/wbic16/nova-phox/gateway.py.bak-$TS; python3 -m py_compile /home/wbic16/nova-phox/gateway.py.new; mv /home/wbic16/nova-phox/gateway.py.new /home/wbic16/nova-phox/gateway.py; ls -la /home/wbic16/nova-phox/gateway.py /home/wbic16/nova-phox/gateway.py.bak-$TS; sha256sum /home/wbic16/nova-phox/gateway.py; systemctl --user restart nova-phox-api.service; sleep 2; systemctl --user is-active nova-phox-api.service; echo HEALTH:; curl -s http://127.0.0.1:18942/api/v2/health; echo; echo COLLECT-NO-TOKEN-EXPECT-401:; curl -s -o /dev/null -w '%{http_code}\n' -X POST http://127.0.0.1:18942/api/v2/collect -H 'Content-Type: application/json' -d '{\"character\":\"theia\"}'"
