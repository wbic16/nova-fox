#!/bin/bash
set +e
echo "=== CONSUMER EE1805 RECON smallone ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=e3e9c39227dff607d647d8ead59eddb3ef031f08"
echo "REBASE_NEEDED_COUNT=$(grep -l REBASE-NEEDED *.md 2>/dev/null | wc -l)"
grep -rn REBASE-NEEDED *.md 2>/dev/null | head; echo "rebase_scan_done"
echo "--- producer worktree ---"
cd ~/nf-build-ee1797 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
echo "parent=$(git rev-parse HEAD^)"
git status --porcelain; echo "status_done"
echo "EXPECTED_PRODUCER=827077b65a0c818acaa66e141f5642e12c0f0752 parent_expected=e3e9c39227dff607d647d8ead59eddb3ef031f08"
git log --oneline -3
git show --stat HEAD | head -40
sha256sum builds/demo179/index.html builds/demo179/lite.html builds/demo179/world.js builds/demo179/game3.js builds/demo179/test3.mjs builds/demo179/_built_module3.mjs builds/demo179/build3.py builds/demo179/page3.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo179/index.html | sort | uniq -c
echo "--- demo178 source hashes (in nf-ship-ee1792 if present, else consumer ee1778) ---"
for d in ~/nf-ship-ee1792 ~/nf-consumer-ee1791; do if [ -d "$d/builds/demo178" ]; then echo "tree=$d"; sha256sum $d/builds/demo178/world.js $d/builds/demo178/game3.js $d/builds/demo178/test3.mjs $d/builds/demo178/build3.py $d/builds/demo178/page3.html $d/builds/demo178/index.html $d/builds/demo178/lite.html; fi; done
echo "--- demo180 free check ---"
ls -d ~/nf-repo/builds/demo180 ~/nf-*/builds/demo180 2>/dev/null || echo "demo180_absent_worktrees"
git -C ~/nf-repo ls-tree -d --name-only origin/exo builds/ | grep demo180 || echo "demo180_absent_exo"
git -C ~/nf-repo ls-remote origin | grep demo180 || echo "demo180_absent_remote_refs"
find ~ -maxdepth 4 -type d -name demo180 2>/dev/null | head; echo "find_done"
ls -d ~/nf-consumer-ee1805 2>/dev/null || echo "consumer_wt_absent"
echo "--- jenkins ---"
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n '); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/158/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build158',d.get('number'),d.get('result'))" 2>&1
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; break; fi; done
echo "--- stress/wiki ---"; ls -l ~/nova-fox-mcp/stress-run.mjs ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/1792/nova-fox.phext ~/fox-phext-launch/site/assets/1792/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1792/manifest.json ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/ | tail -5; echo SLOT_VARIANTS:; ls ~/fox-phext-launch/site/variants/ 2>/dev/null; for ee in 1405 1659; do echo "variant $ee index=$(sha256sum ~/fox-phext-launch/site/variants/$ee/index.html 2>/dev/null | cut -d" " -f1) full=$(sha256sum ~/fox-phext-launch/site/variants/$ee/nova-fox-full.html 2>/dev/null | cut -d" " -f1) files=$(find ~/fox-phext-launch/site/variants/$ee -type f | wc -l)"; done; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null | tail -5' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
