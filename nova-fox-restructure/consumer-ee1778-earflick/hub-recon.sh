#!/bin/bash
set +e
echo "=== CONSUMER EE1778 RECON ear-flick ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=07369836a7a2ccac2c01de9a1aa102662d1c3018"
echo "REBASE_NEEDED_COUNT=$(grep -l REBASE-NEEDED *.md 2>/dev/null | wc -l) files_with=$(grep -c REBASE-NEEDED *.md 2>/dev/null | grep -v ':0' || true)"
grep -rn REBASE-NEEDED *.md 2>/dev/null | head; echo "rebase_scan_done"
echo "--- producer worktree ---"
cd ~/nf-build-ee1773 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
git status --porcelain; echo "status_done"
echo "EXPECTED_PRODUCER_HEAD=07369836a7a2ccac2c01de9a1aa102662d1c3018 (uncommitted feature)"
sha256sum builds/demo175/index.html builds/demo175/world.js builds/demo175/game3.js builds/demo175/test3.mjs builds/demo175/lite.html builds/demo175/_built_module3.mjs builds/demo175/build3.py builds/demo175/page3.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo175/index.html | sort | uniq -c
echo "--- demo174 source hashes (in nf-ship-ee1768) ---"
sha256sum ~/nf-ship-ee1768/builds/demo174/world.js ~/nf-ship-ee1768/builds/demo174/game3.js ~/nf-ship-ee1768/builds/demo174/test3.mjs ~/nf-ship-ee1768/builds/demo174/build3.py ~/nf-ship-ee1768/builds/demo174/page3.html 2>&1
echo "--- demo176 free check ---"
ls -d ~/nf-repo/builds/demo176 ~/nf-*/builds/demo176 2>/dev/null || echo "demo176_absent_worktrees"
git -C ~/nf-repo ls-tree -d --name-only origin/exo builds/ | grep demo176 || echo "demo176_absent_exo"
git -C ~/nf-repo ls-remote origin | grep demo176 || echo "demo176_absent_remote_refs"
find ~ -maxdepth 4 -type d -name demo176 2>/dev/null | head; echo "find_done"
ls -d ~/nf-consumer-ee1778 2>/dev/null || echo "consumer_wt_absent"
echo "--- jenkins ---"
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n ')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n '); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; break; fi; done
echo "--- stress/wiki ---"; ls -l ~/nova-fox-mcp/stress-run.mjs ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/*/nova-fox.phext ~/fox-phext-launch/site/assets/*/nova-fox.phext.gz ~/fox-phext-launch/site/assets/*/manifest.json ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo SLOT_VARIANTS:; ls ~/fox-phext-launch/site/variants/ 2>/dev/null; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
