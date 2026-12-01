#!/bin/bash
set +e
echo "=== CONSUMER EE1401 RECON START ==="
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
echo "demo78_present:"; ls builds/demo78/ | head -30
echo "demo79_present:"; ls builds/demo79/ | head -5
echo "demo80_exists:"; ls -d builds/demo80 2>&1
echo "demo79_cdp_sha=$(sha256sum builds/demo79/cdp_test3.mjs)"
echo "demo78_cdp_sha=$(sha256sum builds/demo78/cdp_test3.mjs)"
echo "demo77_cdp_sha=$(sha256sum builds/demo77/cdp_test3.mjs)"
echo "demo78_index_sha=$(sha256sum builds/demo78/index.html)"
echo "--- workshop worktree ---"
cd ~/nf-workshop || exit 1
echo "ws_branch=$(git branch --show-current) ws_head=$(git rev-parse HEAD)"
ls builds/demo78/ | head -30
for f in world.js game3.js page3.html test3.mjs index.html _built_module3.mjs lite.html cdp_test3.mjs; do echo "ws_demo78_$f=$(sha256sum builds/demo78/$f 2>/dev/null)"; done
cd ~/nf-repo
for f in world.js game3.js page3.html test3.mjs index.html _built_module3.mjs lite.html; do echo "repo_demo77_$f=$(sha256sum builds/demo77/$f 2>/dev/null)"; echo "repo_demo78_$f=$(sha256sum builds/demo78/$f 2>/dev/null)"; done
echo "--- ports in use ---"
ss -ltn | head -30
for p in 9551 9552 9553 9554 9555 9556 9557 9558 9559 9560; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
grep -rn "PORT" ~/nf-repo/builds/demo79/cdp_test3.mjs | grep -i "9455\|955" | head -5
echo "--- jenkins ---"
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1401.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1401.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
