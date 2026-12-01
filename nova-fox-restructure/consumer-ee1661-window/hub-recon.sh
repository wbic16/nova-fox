#!/bin/bash
set +e
echo "=== CONSUMER EE1661 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2"
echo "tracked_dirty_nfrepo=$(git status --porcelain | grep -v '^??' | wc -l)"
git log --oneline -3 origin/exo
for b in ee1652-telemetry ee1656-mobile-presentation; do echo "$b => $(git ls-remote origin $b)"; done
for b in ee1652-telemetry ee1656-mobile-presentation; do
  echo "BRANCH $b tip=$(git rev-parse origin/$b 2>/dev/null) parent=$(git rev-parse origin/$b^ 2>/dev/null)"
  git log --oneline origin/exo..origin/$b 2>/dev/null | head -8
  echo "files_vs_parent:"; git diff --stat origin/$b^ origin/$b 2>/dev/null | tail -20
done
echo "--- telemetry delta vs base 50a1987 (tree demo153) ---"
git diff --stat 50a198764a5ce7dd7d912435d7532966b8c742ec origin/ee1652-telemetry 2>/dev/null | tail -25
echo "--- telemetry name-status vs 50a1987 ---"
git diff --name-status 50a198764a5ce7dd7d912435d7532966b8c742ec origin/ee1652-telemetry 2>/dev/null
echo "--- mobile delta vs base 2bbf88d (tree demo155) ---"
git diff --stat 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2 origin/ee1656-mobile-presentation 2>/dev/null | tail -25
git diff --name-status 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2 origin/ee1656-mobile-presentation 2>/dev/null
echo "--- worktrees ---"
git worktree list
ls -d ~/nf-* 2>/dev/null
echo "--- demo occupancy 153-162 ---"
for n in $(seq 153 162); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN wt:$wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  [ -n "$(git ls-tree --name-only origin/exo builds/demo$n)" ] && OWN="$OWN exo-tree"
  for d in ~/nf-sand-wt ~/nf-atmo ~/nf-variants-wt ~/nf-greeter-repo ~/nf-consumer-ee1657 ~/nf-ship-ee1659; do [ -d "$d/builds/demo$n" ] && OWN="$OWN $d"; done
  echo "demo$n:${OWN:- FREE}"
done
ls ~/nf-repo/builds/
echo "--- chromium ---"
/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '[:space:]')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- stress harness ---"; ls ~/nova-fox-mcp/ 2>/dev/null | head; ls ~/nova-fox-mcp/stress-runs/ 2>/dev/null | tail -5
echo "--- wiki sync script ---"; ls -l ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1; ls ~/wikibox-repo/nova-fox/ 2>/dev/null | head
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; ls ~/fox-phext-launch/site/variants 2>/dev/null | head -3 || echo NO_VARIANTS; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
