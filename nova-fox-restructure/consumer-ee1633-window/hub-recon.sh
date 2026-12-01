#!/bin/bash
set +e
echo "=== CONSUMER EE1633 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- exo head log ---"
git log --oneline -6 origin/exo
echo "--- head commit stat ---"
git show --stat --oneline origin/exo | head -40
echo "--- if head != expected: commits between expected and head ---"
git log --oneline a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4..origin/exo 2>&1 | head -20
for c in $(git rev-list a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4..origin/exo 2>/dev/null); do echo "extra_commit $c:"; git diff --name-only $c^ $c | head -30; echo "extra_touches_builds=$(git diff --name-only $c^ $c | grep -c '^builds/')"; done
echo "--- builds top at origin/exo ---"
git ls-tree --name-only origin/exo builds/ | tail -10
echo "--- root files at origin/exo ---"
git ls-tree --name-only origin/exo | head -30
echo "root_gitignore_at_head=$(git cat-file -e origin/exo:.gitignore 2>/dev/null && echo EXISTS || echo ABSENT)"
echo "root_copytree_at_head=$(git cat-file -e origin/exo:copy-tree.sh 2>/dev/null && echo EXISTS || echo ABSENT)"
echo "--- producer branches ls-remote ---"
for b in ee1632-fgame52-rebase ee1626-fgame98-key-dialog ee1631-git-snapshot-discipline; do echo "$b=$(git ls-remote origin $b)"; done
echo "EXPECTED F52=8e8212c36d7d4e013ea9f38803e45f806c884bf7 F98=a221824(prefix) SNAP=9ed5ac1(prefix)"
echo "--- branch full SHAs + logs ---"
for b in ee1632-fgame52-rebase ee1626-fgame98-key-dialog ee1631-git-snapshot-discipline; do echo "== $b =="; git log --oneline -4 origin/$b 2>&1; done
echo "--- F52 demo142 files check ---"
git ls-tree --name-only origin/ee1632-fgame52-rebase builds/demo142/ | head -20
echo "--- F98 demo140 commit full ---"
git rev-parse origin/ee1626-fgame98-key-dialog
git show --stat --oneline origin/ee1626-fgame98-key-dialog | head -15
echo "--- SNAP branch delta vs base a55d61d (name-only, non-assets) ---"
git rev-parse origin/ee1631-git-snapshot-discipline
git diff --name-only a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4 origin/ee1631-git-snapshot-discipline | grep -v 'assets/[0-9]' | head -60
echo "snap_delta_total=$(git diff --name-only a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4 origin/ee1631-git-snapshot-discipline | wc -l)"
echo "snap_delta_assets=$(git diff --name-only a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4 origin/ee1631-git-snapshot-discipline | grep -c 'assets/')"
echo "--- SNAP root files content sizes ---"
for f in .gitignore copy-tree.sh cadence/GATE-RULES.md; do echo "$f bytes=$(git show origin/ee1631-git-snapshot-discipline:$f 2>/dev/null | wc -c)"; done
echo "--- SNAP build3 guard present? ---"
git show origin/ee1631-git-snapshot-discipline:builds/demo142/build3.py | grep -n "_snapshot_git_guard" | head -10
echo "--- demo141 build3 guard present? (expect absent) ---"
git show origin/exo:builds/demo141/build3.py | grep -n "_snapshot_git_guard" | head -5; echo "grep_done"
echo "--- demo141 stamp at origin/exo ---"
git show origin/exo:builds/demo141/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
git show origin/exo:builds/demo141/index.html | sha256sum
echo "--- worktree list ---"
git worktree list
echo "--- demo numbers 143-152 across ALL worktrees + nf-repo/builds ---"
for n in $(seq 143 152); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branch demo dirs >=141 ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo1(4[3-9]|5[0-2])' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'builders_api_token:' | head -1 | sed 's/.*builders_api_token:[[:space:]]*//;s/[[:space:]]*$//')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1633.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1633.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_number',d.get('number'),'result',d.get('result'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1630/nova-fox.phext ~/fox-phext-launch/site/assets/1630/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1630/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
