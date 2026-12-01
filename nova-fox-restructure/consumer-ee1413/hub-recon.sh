#!/bin/bash
set +e
echo "=== CONSUMER EE1413 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- feature delta f753cdc..a8e152a ---"
git diff --stat f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a a8e152aba2ff0eb12135f1845c8b96f059cd914c 2>&1 | head -40
git diff --name-only f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a a8e152aba2ff0eb12135f1845c8b96f059cd914c 2>&1
echo "demo81_exists:"; ls -d builds/demo81 2>&1
echo "demo81_index_sha=$(sha256sum builds/demo81/index.html 2>/dev/null)"
echo "expected_index_sha=ad232f8bfb3e8bd77300a4cfa6b69b1d4bf236ce14475d87bd21044680949600"
echo "demo81_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo81/index.html | sort | uniq -c
echo "demo81_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo81/game3.js builds/demo81/page3.html 2>/dev/null | sort | uniq -c
echo "demo81_title:"; grep -o "Nova Fox (EE[0-9]*)" builds/demo81/page3.html | head -3
echo "--- jenkins ---"
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1413.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1413.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
for p in 9569 9570 9571 9572 9573 9574 9575 9576 9577 9578 9579 9580; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
