#!/bin/bash
set +e
echo "=== CONSUMER EE1628 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=8bf735ef046506235ae0de97332aca0297f01eb6"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- exo head log + what the cadence commit touched ---"
git log --oneline -3 origin/exo
git show --stat --oneline origin/exo | head -30
echo "cadence_parent=$(git rev-parse origin/exo^)"
git diff --name-only origin/exo^ origin/exo | head -30
echo "cadence_touches_builds=$(git diff --name-only origin/exo^ origin/exo | grep -c '^builds/')"
echo "--- builds top at origin/exo ---"
git ls-tree --name-only origin/exo builds/ | tail -8
echo "--- producer branches ls-remote ---"
for b in ee1622-fgame93-rebase ee1624-fgame94-rebase ee1626-fgame96-rebase ee1627-fgame97-rebase ee1617-portal-arrival ee1624-mod-music-core; do echo "$b=$(git ls-remote origin $b)"; done
echo "EXPECTED F93=553786b36f81a1371db02cadbda2cbfeec25cd1b F94=8ce1551a3af594bf19ff69341654297fe6e9f446 F96=531f79a47bb013a5ba2b96f78ddbd9d172c8e8a3 F97=c1edee1893efd3124722703d383854ad64b2b7ec F52=f1498fc04cf1c68bf68f040c6761a94162526ee4 MOD=d29ac631fe8c9ebb569cfa23e2ef8cedc209e61b"
echo "--- demo135 stamp at origin/exo ---"
git show origin/exo:builds/demo135/index.html | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
echo "--- worktree list ---"
git worktree list
echo "--- demo numbers 141-150 across ALL worktrees ---"
for n in $(seq 141 150); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
[ -d ~/nf-repo/builds/demo141 ] && echo "demo141 EXISTS in nf-repo/builds" || echo "demo141 absent in nf-repo/builds"
echo "--- remote branch demo dirs >=138 ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo1(4[0-9]|50)' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -o 'builders_api_token:[^[:space:]]*' | head -1 | cut -d: -f2- | tr -d '[:space:]')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1628.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1628.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1621/nova-fox.phext ~/fox-phext-launch/site/assets/1621/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1621/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
