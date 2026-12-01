#!/bin/bash
set +e
echo "=== CONSUMER EE1645 RECON2 (jenkins+awsbox) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | python3 -c "import sys; [print(l.split(':',1)[1].strip()) for l in sys.stdin if l.startswith('builders_api_token')]" | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_number',d.get('number'),'result',d.get('result'),'building',d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1630/nova-fox.phext ~/fox-phext-launch/site/assets/1630/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1630/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON2 DONE ==="
