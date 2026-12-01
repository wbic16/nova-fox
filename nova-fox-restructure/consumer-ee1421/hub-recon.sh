#!/bin/bash
set +e
echo "=== CONSUMER EE1421 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -6
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- REBASE-NEEDED grep top-level *.md ---"
for f in *.md; do echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "--- feature ancestor check ---"
git merge-base --is-ancestor c8e7068c7b5fbba15d84920d6d798ad897564395 HEAD && echo "c8e7068 IS ancestor of HEAD" || echo "c8e7068 NOT ancestor of HEAD"
echo "--- head vs 2089be0 (MR-time head) ---"
if [ "$(git rev-parse HEAD)" != "2089be077a71bffba59e3764180f9eddbf68b1ea" ]; then
  echo "HEAD MOVED beyond 2089be0; intervening commits:"
  git log --oneline 2089be077a71bffba59e3764180f9eddbf68b1ea..HEAD
  git diff --stat 2089be077a71bffba59e3764180f9eddbf68b1ea..HEAD | tail -20
  git diff --name-only 2089be077a71bffba59e3764180f9eddbf68b1ea..HEAD | grep -E "builds/demo82|cdp_test3" && echo "INTERVENING_TOUCHES_FEATURE" || echo "intervening does not touch demo82/cdp_test3"
else
  echo "head == 2089be0 (unchanged since MR)"
fi
echo "--- feature delta 500eb1d..c8e7068 name-only (tree-level) ---"
git diff --name-only 500eb1da36b48722630f509918dc7f1a8032369f c8e7068c7b5fbba15d84920d6d798ad897564395 | head -5
echo "(tree-add commit; within-tree delta vs demo81 is cdp_test3.mjs only per MR)"
echo "demo82_exists:"; ls -d builds/demo82 2>&1
echo "demo83_exists:"; ls -d builds/demo83 2>&1; echo "demo83_ls_exit=$?"
git status --porcelain -- builds/demo83 | head -5
echo "demo82_index_sha=$(sha256sum builds/demo82/index.html 2>/dev/null)"
echo "expected_index_sha=6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990"
echo "demo82_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo82/index.html | sort | uniq -c
echo "demo82_tokens:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo82/game3.js builds/demo82/page3.html 2>/dev/null | sort | uniq -c
echo "demo82_title:"; grep -o "Nova Fox (EE[0-9]*)" builds/demo82/page3.html | head -3
echo "--- jenkins ---"
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1421.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1421.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
for p in 9561 9570 9571 9572 9573 9574 9575 9576 9577 9578 9579 9580; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
