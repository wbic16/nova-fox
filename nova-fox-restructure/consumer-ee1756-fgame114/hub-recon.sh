#!/bin/bash
set +e
echo "=== CONSUMER EE1756 RECON F-GAME-114 guardian-wall ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=bc23c7f4084f6b8337b18ef0a492a20492f23f92"
echo "--- producer worktree ---"
cd ~/nf-build-ee1747 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD)"
git status --porcelain
echo "EXPECTED_FEATURE=0689864350cb77e0b8b53c953e97fcb8379b0c10"
sha256sum builds/demo171/index.html builds/demo171/world.js builds/demo171/game3.js builds/demo171/test3.mjs builds/demo171/lite.html builds/demo171/_built_module3.mjs builds/demo171/build3.py builds/demo171/page3.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo171/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo171/lite.html | sort | uniq -c
echo "--- demo170 source hashes (in nf-ship-ee1743) ---"
sha256sum ~/nf-ship-ee1743/builds/demo170/world.js ~/nf-ship-ee1743/builds/demo170/test3.mjs ~/nf-ship-ee1743/builds/demo170/game3.js ~/nf-ship-ee1743/builds/demo170/build3.py ~/nf-ship-ee1743/builds/demo170/page3.html 2>&1
echo "--- demo172 free check ---"
ls -d ~/nf-repo/builds/demo172 ~/nf-*/builds/demo172 2>/dev/null || echo "demo172_absent_worktrees"
git -C ~/nf-repo ls-tree -d --name-only origin/exo builds/ | grep demo172 || echo "demo172_absent_exo"
git -C ~/nf-repo ls-remote origin | grep demo172 || echo "demo172_absent_remote_refs"
ls -d ~/nf-consumer-ee1756 2>/dev/null || echo "consumer_wt_absent"
echo "--- jenkins ---"
TOKEN=$( { cat /root/ldap-credentials.txt 2>/dev/null || sudo -n cat /root/ldap-credentials.txt 2>/dev/null; } | awk -F: '/^builders_api_token:/{v=$2; gsub(/^[ \t]+|[ \t]+$/,"",v); print v}' )
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; break; fi; done
echo "--- stress/wiki ---"; ls -l ~/nova-fox-mcp/stress-run.mjs ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/*/nova-fox.phext ~/fox-phext-launch/site/assets/*/nova-fox.phext.gz ~/fox-phext-launch/site/assets/*/manifest.json ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo SLOT_VARIANTS:; ls ~/fox-phext-launch/site/variants/ 2>/dev/null; for ee in 1405 1659; do echo "variant $ee files=$(find ~/fox-phext-launch/site/variants/$ee -type f 2>/dev/null | wc -l) index_sha=$(sha256sum ~/fox-phext-launch/site/variants/$ee/index.html 2>/dev/null | cut -d" " -f1) full_sha=$(sha256sum ~/fox-phext-launch/site/variants/$ee/nova-fox-full.html 2>/dev/null | cut -d" " -f1)"; done; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
