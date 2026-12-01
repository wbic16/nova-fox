#!/bin/bash
set +e
echo "=== CONSUMER EE1591 MESA+D1+XS1 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=e80a801fff42f893792ab9974c368d66479e51d4"
echo "HEAD_MATCH: $([ "$(git rev-parse HEAD)" = "e80a801fff42f893792ab9974c368d66479e51d4" ] && echo YES || echo NO)"
git log --oneline -4
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- REBASE-NEEDED grep top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- producer branches ---"
echo "lsremote_d1=$(git ls-remote origin ee1586-dopamine-d1)"
echo "EXPECTED_D1=e782c3cdb40d36a93d00a9d170febbbbe21a501e"
echo "lsremote_xs1=$(git ls-remote origin ee1588-exosand-xs1)"
echo "EXPECTED_XS1=d5d22ce2e6e32fe626054283107d2d9cb40f716b"
echo "d1_worktree_head=$(git -C ~/nf-d1-ee1586 rev-parse HEAD 2>&1)"
echo "xs1_worktree_head=$(git -C ~/nf-xs1-ee1588 rev-parse HEAD 2>&1)"
echo "--- worktrees ---"
git worktree list
echo "--- demo trees across ALL worktrees (max per wt) ---"
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do echo "WT $wt:"; ls "$wt/builds" 2>/dev/null | grep -E '^demo' | sort -V | tail -3; done
echo "--- demo dirs on exo head tree ---"
git ls-tree --name-only origin/exo builds/ | grep -E 'demo' | sort -V | tail -6
echo "demo118_exists_anywhere:"
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo118" ] && { echo "demo118 EXISTS in $wt"; FOUND=1; }; done
[ "$FOUND" = "0" ] && echo "demo118 FREE everywhere"
echo "--- head demo116 stamp + index ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo116/index.html | sort | uniq -c
sha256sum builds/demo116/index.html; wc -c builds/demo116/index.html
echo "demo116_files_at_head=$(git ls-tree -r --name-only origin/exo builds/demo116 | wc -l)"
echo "--- D1 delta files vs base dd3e97f (demo115 tree) ---"
git diff --name-only dd3e97fdecd70805c20e58300d44e32f2e58b694 e782c3cdb40d36a93d00a9d170febbbbe21a501e -- builds/demo115 | head -20
echo "--- D1 hand files base-vs-prod byte sizes ---"
for f in page3.html game3.js test3.mjs; do
  echo "$f base114=$(git show dd3e97fdecd70805c20e58300d44e32f2e58b694:builds/demo114/$f | wc -c) prod115=$(git show e782c3cdb40d36a93d00a9d170febbbbe21a501e:builds/demo115/$f | wc -c) head116=$(git show e80a801fff42f893792ab9974c368d66479e51d4:builds/demo116/$f | wc -c)"
done
echo "--- XS1 delta files vs base e80a801 (demo117 tree) ---"
git diff --name-only e80a801fff42f893792ab9974c368d66479e51d4 d5d22ce2e6e32fe626054283107d2d9cb40f716b -- builds/demo117 | head -20
for f in world.js game3.js test3.mjs; do
  echo "$f base116=$(git show e80a801fff42f893792ab9974c368d66479e51d4:builds/demo116/$f | wc -c) prod117=$(git show d5d22ce2e6e32fe626054283107d2d9cb40f716b:builds/demo117/$f | wc -c)"
done
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | grep 'builders_api_token:' | head -1 | sed 's/^[^:]*:[[:space:]]*//' | tr -d "\"' \r")
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1591.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1591.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
