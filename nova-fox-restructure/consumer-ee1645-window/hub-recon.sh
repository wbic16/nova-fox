#!/bin/bash
set +e
echo "=== CONSUMER EE1645 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=c443d5c6ed614e9a3d58d726ed7b4a103bd88669"
echo "tracked_dirty_nfrepo=$(git status --porcelain | grep -v '^??' | wc -l)"
git log --oneline -3 origin/exo
echo "--- builds at exo ---"; git ls-tree --name-only origin/exo builds/
echo "--- producer branches ---"
echo "lsremote_f98fresh=$(git ls-remote origin ee1641-fgame98-rebase-fresh)"
echo "EXPECTED_F98FRESH=1b6b167f938a6abf44723456de87b257dc2bcaf7"
echo "lsremote_harness=$(git ls-remote origin ee1645-door-harness-fix)"
echo "EXPECTED_HARNESS=a9549353606efee44a54316e1db15c31dea3d34e"
git fetch origin ee1641-fgame98-rebase-fresh ee1645-door-harness-fix 2>&1; echo "fetch_branches_exit=$?"
for b in consumer-ee1638 ee1641-fgame98-rebase-fresh ee1645-door-harness-fix; do echo "local_branch $b=$(git rev-parse --verify $b 2>/dev/null || echo MISSING)"; done
echo "b32bf55_obj=$(git cat-file -t b32bf55519a54cf2659deba2ceb0e02f745e6f13 2>/dev/null || echo MISSING)"
echo "--- branch trees ---"
git ls-tree --name-only ee1641-fgame98-rebase-fresh builds/ 2>/dev/null
git ls-tree --name-only ee1645-door-harness-fix builds/ 2>/dev/null
git show ee1641-fgame98-rebase-fresh:builds/demo146/test3.mjs 2>/dev/null | grep -c 'F-GAME-98'; echo "f98_block_count_above"
git show ee1641-fgame98-rebase-fresh:builds/demo146/test3.mjs 2>/dev/null | grep -c 'F-GAME-52'; echo "f52_block_count_in_demo146_above"
git show ee1645-door-harness-fix:builds/demo147/cdp_test3.mjs 2>/dev/null | grep -n 'doorSnap' | head -3
echo "--- demo148 free check ---"
git worktree list
for n in 146 147 148 149; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "nf_repo_builds:"; ls ~/nf-repo/builds/
echo "remote_branches_with_demo148:"; git ls-remote origin | grep -i demo148 || echo NONE
echo "nf_consumer_ee1645_exists=$([ -d ~/nf-consumer-ee1645 ] && echo YES || echo NO)"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=<redacted>
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_number',d.get('number'),'result',d.get('result'),'building',d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1630/nova-fox.phext ~/fox-phext-launch/site/assets/1630/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1630/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
