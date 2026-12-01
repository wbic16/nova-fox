#!/bin/bash
set +e
echo "=== CONSUMER EE1701 RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=f2c3285284351088af06b7a8952410ea4abfa7bd"
echo "--- consumer worktree demo160 ---"
cd ~/nf-consumer-ee1693 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
echo "demo160_index_sha=$(sha256sum builds/demo160/index.html)"
echo "EXPECTED_INDEX_SHA=12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo160/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo160/lite.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo160/game3.js | sort | uniq -c
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(echo "$RAW" | grep -oP 'builders_api_token:\s*\K\S+' || true)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
if ss -ltn | grep -q ":9596 "; then echo "port 9596 BUSY"; else echo "port 9596 FREE"; fi
echo "--- stress harness ---"; ls ~/nova-fox-mcp/stress-runs/ 2>/dev/null | tail -3; ls -l ~/nova-fox-mcp/stress-run.mjs ~/nova-fox-mcp/stress-README.md 2>&1
echo "--- wiki sync ---"; ls -l ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/*/nova-fox.phext ~/fox-phext-launch/site/assets/*/manifest.json ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; ls ~/fox-phext-launch/site/variants/ 2>/dev/null; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
