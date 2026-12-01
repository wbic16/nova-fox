#!/bin/bash
set +e
echo "=== CONSUMER EE1651 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD)"
echo "remotes:"; git remote -v
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=50a198764a5ce7dd7d912435d7532966b8c742ec"
echo "EXPECTED_PARENT=faadba3b082fc412a86d0933e02c489469676654"
echo "exo_parent=$(git rev-parse origin/exo^ 2>/dev/null)"
echo "tracked_dirty_nfrepo=$(git status --porcelain | grep -v '^??' | wc -l)"
git log --oneline -3 origin/exo
echo "--- builds at exo ---"; git ls-tree --name-only origin/exo builds/
echo "--- demo148 tree files ---"; git ls-tree --name-only origin/exo builds/demo148/ | head -40
echo "--- demo148 assets dirs ---"; git ls-tree --name-only origin/exo builds/demo148/assets/ 2>/dev/null
echo "--- demo148 NF stamp ---"; git show origin/exo:builds/demo148/game3.js | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
echo "--- archive branch hunt ---"
echo "all_remotes_lsremote_dance:"; git ls-remote origin | grep -i "dance\|ee1637" || echo NONE_ON_ORIGIN
for d in ~/nf-greeter-repo ~/nf-repo-archive ~/nova-fox-archive ~/nf-archive; do echo "dir $d exists=$([ -d $d ] && echo YES || echo NO)"; done
ls -d ~/*/ 2>/dev/null | head -40
for r in ~/nf-greeter-repo; do
  if [ -d "$r/.git" ] || [ -f "$r/.git" ]; then
    echo "--- $r ---"; git -C "$r" remote -v; git -C "$r" branch -a | head -20
    echo "dance_local=$(git -C "$r" rev-parse --verify ee1637-dance-emote 2>/dev/null || echo MISSING)"
    echo "dance_lsremote=$(git -C "$r" ls-remote origin ee1637-dance-emote 2>/dev/null)"
  fi
done
echo "EXPECTED_DANCE=746913f (prefix; full sha from ls-remote)"
echo "EXPECTED_ARCHIVE_PARENT=a55d61d (prefix)"
echo "--- worktrees ---"; git worktree list
echo "--- demo149 free check (nf-repo) ---"
for n in 148 149 150; do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "nf_repo_builds:"; ls ~/nf-repo/builds/
echo "remote_branches_with_demo149:"; git ls-remote origin | grep -i demo149 || echo NONE
echo "exo_tree_demo149:"; git ls-tree --name-only origin/exo builds/demo149 2>/dev/null || echo ABSENT
echo "nf_consumer_ee1651_exists=$([ -d ~/nf-consumer-ee1651 ] && echo YES || echo NO)"
echo "--- chromium runner path ---"
ls -la ~/.cache/ms-playwright/ 2>&1 | head -5
/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1; echo "chrome_version_exit=$?"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=<redacted>
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_number',d.get('number'),'result',d.get('result'),'building',d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- stress harness ---"
ls ~/nova-fox-mcp/ 2>/dev/null | head -20
echo "--- stress README ---"; cat ~/nova-fox-mcp/stress-README.md 2>/dev/null | head -120
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1648/nova-fox.phext ~/fox-phext-launch/site/assets/1648/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1648/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
