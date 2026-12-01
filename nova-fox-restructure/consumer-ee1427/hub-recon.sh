#!/bin/bash
set +e
echo "=== CONSUMER EE1427 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -8
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- REBASE-NEEDED grep top-level *.md ---"
for f in *.md; do echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "--- feature ancestor check ---"
git merge-base --is-ancestor c8e7068c7b5fbba15d84920d6d798ad897564395 HEAD && echo "c8e7068 IS ancestor of HEAD" || echo "c8e7068 NOT ancestor of HEAD"
echo "--- head vs 2089be0 ---"
if [ "$(git rev-parse HEAD)" != "2089be077a71bffba59e3764180f9eddbf68b1ea" ]; then
  echo "HEAD MOVED beyond 2089be0; intervening:"
  git log --oneline 2089be077a71bffba59e3764180f9eddbf68b1ea..HEAD
  git diff --stat 2089be077a71bffba59e3764180f9eddbf68b1ea..HEAD | tail -30
else
  echo "head == 2089be0 (unchanged since MR)"
fi
echo "demo82_exists:"; ls -d builds/demo82 2>&1
echo "demo82_index_sha=$(sha256sum builds/demo82/index.html 2>/dev/null)"
echo "expected_index_sha=6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990"
echo "demo82_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo82/index.html | sort | uniq -c
echo "demo82_title:"; grep -o "Nova Fox (EE[0-9]*)" builds/demo82/page3.html | head -3
echo "--- demo tree name availability (nf-repo + all ~/nf-* worktrees) ---"
ls builds/ | grep -E '^demo' | sort -V | tail -20
for d in ~/nf-repo ~/nf-*; do
  [ -d "$d/builds" ] || continue
  echo "worktree $d : demo83=$(ls -d $d/builds/demo83 2>/dev/null || echo absent) demo84=$(ls -d $d/builds/demo84 2>/dev/null || echo absent) demo85=$(ls -d $d/builds/demo85 2>/dev/null || echo absent) demo86=$(ls -d $d/builds/demo86 2>/dev/null || echo absent) demo87=$(ls -d $d/builds/demo87 2>/dev/null || echo absent) demo88=$(ls -d $d/builds/demo88 2>/dev/null || echo absent)"
done
git worktree list 2>&1 | head -80
ls -d ~/nf-* 2>/dev/null
echo "--- jenkins ---"
TOKEN=$(grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//;s/[[:space:]]*$//' | tr -d '"' | tr -d "'")
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep 'builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/.*builders_api_token:[[:space:]]*//;s/[[:space:]]*$//' | tr -d '"' | tr -d "'"); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job1427.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job1427.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports ---"
for p in 9561 9570 9571 9572 9573 9574 9575 9576 9577 9578 9579 9580 9581 9582 9583 9584 9585; do ss -ltn | grep -q ":$p " && echo "port $p BUSY" || echo "port $p FREE"; done
echo "--- awsbox staging + webroot BEFORE (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
