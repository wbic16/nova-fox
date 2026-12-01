#!/bin/bash
set +e
echo "=== CONSUMER EE1657 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "nf_repo_branch=$(git branch --show-current) nf_repo_head=$(git rev-parse HEAD)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=23ff4babad9d328b436ce1285331a20bd5a185da"
echo "exo_parent=$(git rev-parse origin/exo^ 2>/dev/null)"
echo "tracked_dirty_nfrepo=$(git status --porcelain | grep -v '^??' | wc -l)"
git log --oneline -3 origin/exo
echo "--- producer branches ls-remote ---"
for b in ee1648-exosand-micro-opt ee1649-atmo-lighting ee1649-atmo-water ee1649-atmo-wind ee1649-historic-variants ee1652-fgame114-guardian-wall; do echo "$b => $(git ls-remote origin $b)"; done
echo "EXPECTED: exosand 2a26ded* atmo? historic 35a8677*"
echo "--- branch logs (tip, parent, commits not in exo) ---"
for b in ee1648-exosand-micro-opt ee1649-atmo-lighting ee1649-atmo-water ee1649-atmo-wind ee1649-historic-variants; do
  echo "BRANCH $b tip=$(git rev-parse origin/$b) parent=$(git rev-parse origin/$b^ 2>/dev/null)"
  git log --oneline origin/exo..origin/$b | head -5
  echo "files_vs_parent:"; git diff --stat origin/$b^ origin/$b | tail -8
done
echo "--- stacked diff stats ---"
echo "lighting_vs_base50a1987:"; git diff --stat 50a198764a5ce7dd7d912435d7532966b8c742ec origin/ee1649-atmo-lighting -- builds/demo150/world.js builds/demo150/game3.js builds/demo150/test3.mjs builds/demo150/page3.html 2>/dev/null | tail -6
echo "water_vs_lighting:"; git diff --stat origin/ee1649-atmo-lighting origin/ee1649-atmo-water -- builds/demo150/world.js builds/demo151/world.js builds/demo150/game3.js builds/demo151/game3.js builds/demo150/test3.mjs builds/demo151/test3.mjs 2>/dev/null | tail -8
echo "wind_vs_water:"; git diff --stat origin/ee1649-atmo-water origin/ee1649-atmo-wind | tail -8
echo "historic_vs_base:"; git diff --stat 50a198764a5ce7dd7d912435d7532966b8c742ec origin/ee1649-historic-variants | tail -8
echo "exosand_vs_base_c443d5c:"; git diff --stat c443d5c origin/ee1648-exosand-micro-opt 2>/dev/null | tail -8 || echo "c443d5c short sha resolve: $(git rev-parse c443d5c 2>/dev/null)"
echo "--- worktrees all repos ---"
git worktree list
for r in ~/nf-greeter-repo ~/nf-sand-wt ~/nf-atmo ~/nf-variants-wt; do [ -e "$r/.git" ] && { echo "repo $r:"; git -C "$r" worktree list 2>/dev/null; git -C "$r" branch --show-current 2>/dev/null; }; done
ls -d ~/nf-* 2>/dev/null
echo "--- demo number occupancy 149-162 ---"
for n in $(seq 149 162); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN wt:$wt"; done
  [ -d ~/nf-repo/builds/demo$n ] && OWN="$OWN nf-repo-builds"
  git ls-tree --name-only origin/exo builds/demo$n >/dev/null 2>&1 && [ -n "$(git ls-tree --name-only origin/exo builds/demo$n)" ] && OWN="$OWN exo-tree"
  for d in ~/nf-sand-wt ~/nf-atmo ~/nf-variants-wt ~/nf-greeter-repo; do [ -d "$d/builds/demo$n" ] && OWN="$OWN $d"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "nf_repo_builds:"; ls ~/nf-repo/builds/
echo "remote_branch_names_demo:"; git ls-remote origin | grep -i demo || echo NONE
echo "--- chromium runner path ---"
/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1; echo "chrome_version_exit=$?"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '\r')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_number',d.get('number'),'result',d.get('result'),'building',d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- stress harness ---"
ls ~/nova-fox-mcp/ 2>/dev/null | head -20
head -60 ~/nova-fox-mcp/stress-README.md 2>/dev/null
echo "--- nf-variants archive ---"
ls ~/nf-variants/ 2>/dev/null; du -sh ~/nf-variants 2>/dev/null
cat ~/nf-variants/manifest.json 2>/dev/null | head -40
for d in ~/nf-variants/*/; do echo "$d files=$(find $d -type f | wc -l) size=$(du -sh $d | cut -f1)"; ls "$d" | head -5; done 2>/dev/null | head -60
echo "--- wiki sync hints ---"
ls -d ~/nf-wiki* ~/nova-fox-wiki* ~/fox-wiki* 2>/dev/null || echo NO_WIKI_DIRS
find ~ -maxdepth 2 -iname "*wiki*" 2>/dev/null | head -10
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1654/nova-fox.phext ~/fox-phext-launch/site/assets/1654/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1654/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/; ls ~/fox-phext-launch/site/assets/; ls ~/fox-phext-launch/site/variants 2>/dev/null || echo NO_VARIANTS_IN_SLOT; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null; ls /sites/web/fox.phext.io/variants 2>/dev/null || echo NO_VARIANTS_IN_WEBROOT' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
