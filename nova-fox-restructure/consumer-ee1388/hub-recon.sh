#!/bin/bash
set +e
echo "=== CONSUMER EE1388 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "log:"; git log --oneline -4
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "demo77_harness_sha=$(sha256sum builds/demo77/cdp_test3.mjs)"
echo "demo77_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo77/game3.js builds/demo77/page3.html 2>/dev/null | sort | uniq -c; grep -o "Nova Fox (EE[0-9]*)" builds/demo77/page3.html | head -3
echo "--- ladderfix worktree ---"
cd ~/nf-ladderfix || exit 1
echo "lf_branch=$(git branch --show-current) lf_head=$(git rev-parse HEAD) lf_parent=$(git rev-parse HEAD^)"
git show --stat HEAD | head -20
echo "lf_delta_files:"; git diff --name-only HEAD^ HEAD
echo "lf_harness_sha=$(sha256sum builds/demo77/cdp_test3.mjs)"
echo "--- jenkins ---"
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1388.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1388.json')); print('params',[(p.get('name'),p.get('defaultParameterValue',{}).get('value')) for a in d.get('actions',[]) if a for p in a.get('parameterDefinitions',[])]); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "port9551:"; ss -ltn | grep 9551 || echo "9551 FREE"
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sudo -n sha256sum /sites/web/fox.phext.io/index.html 2>/dev/null || sha256sum /sites/web/fox.phext.io/index.html 2>/dev/null || echo webroot_read_failed; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
