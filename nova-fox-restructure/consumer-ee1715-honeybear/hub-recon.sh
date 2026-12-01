#!/bin/bash
set +e
echo "=== CONSUMER EE1715 RECON honeybear ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=9df44ecd720a8c34889b5d2a40f099b89de9aa13"
echo "--- producer worktree ---"
cd ~/nf-build-ee1710 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
git status --porcelain
sha256sum builds/demo163/index.html builds/demo163/world.js builds/demo163/game3.js builds/demo163/test3.mjs builds/demo163/lite.html builds/demo163/_built_module3.mjs builds/demo163/build3.py builds/demo163/page3.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo163/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo163/lite.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo163/game3.js | sort | uniq -c
echo "--- demo164 free check ---"
ls -d ~/nf-repo/builds/demo164 ~/nf-*/builds/demo164 2>/dev/null || echo "demo164_absent_worktrees"
git -C ~/nf-repo ls-tree -d --name-only origin/exo builds/ | grep demo164 || echo "demo164_absent_exo"
ls -d ~/nf-consumer-ee1715 2>/dev/null || echo "consumer_wt_absent"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(echo "$RAW" | grep -oP 'builders_api_token:\s*\K\S+' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
if ss -ltn | grep -q ":9596 "; then echo "port 9596 BUSY"; else echo "port 9596 FREE"; fi
echo "--- stress/wiki ---"; ls -l ~/nova-fox-mcp/stress-run.mjs ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/*/nova-fox.phext ~/fox-phext-launch/site/assets/*/manifest.json ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo SLOT_VARIANTS:; ls ~/fox-phext-launch/site/variants/ 2>/dev/null; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
