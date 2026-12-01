#!/bin/bash
set +e
echo "=== CONSUMER EE1638 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_FRESH_EXO=c443d5c6ed614e9a3d58d726ed7b4a103bd88669"
echo "local_exo_branch=$(git rev-parse exo 2>/dev/null)"
echo "mint_initial_lsremote=$(git ls-remote origin refs/tags/mint-initial)"
echo "tracked_dirty_nfrepo=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- fresh exo log ---"
git log --oneline -5 origin/exo
echo "--- builds at fresh exo ---"
git ls-tree --name-only origin/exo builds/
echo "--- root files at fresh exo ---"
git ls-tree --name-only origin/exo
echo "--- snapshot discipline in import ---"
echo "gitignore:"; git show origin/exo:.gitignore 2>&1
echo "copytree_exists=$(git cat-file -e origin/exo:copy-tree.sh 2>/dev/null && echo YES || echo NO)"
git show origin/exo:copy-tree.sh 2>/dev/null | head -20
echo "build3_guard_lines:"; git show origin/exo:builds/demo142/build3.py 2>/dev/null | grep -n "_snapshot_git_guard" | head -5
echo "demo142_files:"; git ls-tree --name-only origin/exo builds/demo142/ | head -40
echo "demo142_file_count=$(git ls-tree -r --name-only origin/exo builds/demo142/ | wc -l)"
echo "demo142_snapshot_dirs=$(git ls-tree -r --name-only origin/exo builds/demo142/ | grep -c 'assets/[0-9]')"
echo "demo142_NF_in_index:"; git show origin/exo:builds/demo142/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
echo "demo142_NF_in_game3:"; git show origin/exo:builds/demo142/game3.js | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
echo "demo142_index_sha:"; git show origin/exo:builds/demo142/index.html | sha256sum
echo "--- delta sources ---"
echo "lsremote_f98_rebase=$(git ls-remote origin ee1637-fgame98-rebase)"
echo "EXPECTED_F98=5235bb389f73a467f6219ef2574861eb300c9022"
git fetch origin ee1637-fgame98-rebase 2>&1; echo "fetch_f98_exit=$?"
echo "fetched_f98=$(git rev-parse FETCH_HEAD)"
echo "f98_demo144_files:"; git ls-tree --name-only FETCH_HEAD builds/demo144/ | head -30
for b in consumer-ee1633 ee1632-fgame52-rebase ee1617-portal-arrival ee1626-fgame98-key-dialog; do echo "local_branch $b=$(git rev-parse --verify $b 2>/dev/null || echo MISSING)"; done
echo "EXPECTED consumer-ee1633=257d7d9b2a10a0c063307e363d8edd403dcdb7d3 F52=8e8212c36d7d4e013ea9f38803e45f806c884bf7 ee1617=f1498fc04cf1c68bf68f040c6761a94162526ee4 F98orig=cb71d156fbfd9f7f73a4db0ee8ddcb4ae9ec842d"
echo "obj_a55d61d=$(git cat-file -t a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4 2>/dev/null || echo MISSING)"
echo "obj_4cb8b3a=$(git cat-file -t 4cb8b3a 2>/dev/null || echo MISSING)"
echo "--- archive remote ---"
git ls-remote git@github.com:wbic16/nova-fox-archive.git exo ee1632-fgame52-rebase ee1617-portal-arrival ee1626-fgame98-key-dialog 2>&1 | head -10
echo "--- f52 covers ee1617? (f1498fc ancestor of 8e8212c or same delta) ---"
git merge-base --is-ancestor f1498fc04cf1c68bf68f040c6761a94162526ee4 8e8212c36d7d4e013ea9f38803e45f806c884bf7 2>/dev/null; echo "ancestor_exit=$?"
git log --oneline -3 8e8212c36d7d4e013ea9f38803e45f806c884bf7 2>&1
git log --oneline -3 f1498fc04cf1c68bf68f040c6761a94162526ee4 2>&1
echo "--- worktrees + demo145 free check ---"
git worktree list
for n in 143 144 145 146; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "nf_consumer_ee1638_exists=$([ -d ~/nf-consumer-ee1638 ] && echo YES || echo NO)"
echo "producer_f98_wt_status:"; git -C ~/nf-producer-ee1636-f98 status --porcelain 2>&1 | head -5; git -C ~/nf-producer-ee1636-f98 rev-parse HEAD 2>&1
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=<redacted>
[ -z "$TOKEN" ] && TOKEN=<redacted> '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_number',d.get('number'),'result',d.get('result'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1630/nova-fox.phext ~/fox-phext-launch/site/assets/1630/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1630/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
