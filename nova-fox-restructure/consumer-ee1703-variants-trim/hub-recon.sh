#!/bin/bash
set +e
echo "=== CONSUMER EE1703 RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=db9dbb07873d583ca00f0e2902de683d29b43ae6"
echo "trim_lsremote=$(git ls-remote origin ee1697-variants-trim)"
echo "EXPECTED_TRIM=5d6547409ddf2220857e398781233a6fa51e301d"
echo "--- trim worktree ---"
cd ~/nf-trim-ee1697 || exit 1
echo "branch=$(git branch --show-current) head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
echo "--- delta demo161 vs demo160 (names) ---"
git diff --name-status f2c3285284351088af06b7a8952410ea4abfa7bd 5d6547409ddf2220857e398781233a6fa51e301d -- builds/ | head -60
echo "--- delta file hashes trim ---"
for f in regen-variants.py variants-registry.json page3.html test3.mjs index.html lite.html game3.js _built_module3.mjs; do sha256sum builds/demo161/$f 2>/dev/null; done
echo "--- demo160 at db9dbb0 hashes ---"
git show db9dbb07873d583ca00f0e2902de683d29b43ae6:builds/demo160/game3.js | sha256sum
for f in regen-variants.py variants-registry.json page3.html test3.mjs index.html lite.html game3.js; do git show db9dbb07873d583ca00f0e2902de683d29b43ae6:builds/demo160/$f 2>/dev/null | sha256sum | sed "s/-/$f/"; done
echo "--- registry ---"
cat builds/demo161/variants-registry.json | head -c 2000; echo
grep -n "LISTED_EES" builds/demo161/regen-variants.py
echo "--- archive integrity ---"
sha256sum ~/nf-variants/manifest.json ~/nf-variants/fragments.json
ls ~/nf-variants/ | grep -E '^[0-9]+$' | sort -n | tr '\n' ' '; echo
echo "--- demo162 free check ---"
ls -d ~/nf-repo/builds/demo162 ~/nf-*/builds/demo162 2>/dev/null || echo "demo162_absent_worktrees"
git ls-tree -d --name-only origin/exo builds/ | grep demo162 || echo "demo162_absent_exo"
ls ~/nf-repo/*.sh ~/nf-repo/copy-tree.sh 2>/dev/null; ls builds/demo160/copy-tree.sh copy-tree.sh 2>/dev/null; find . -maxdepth 2 -name "copy-tree.sh" 2>/dev/null | head
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -oP 'builders_api_token:\s*\K\S+' | head -1); [ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | sed -n 's/.*builders_api_token:[[:space:]]*//p' | head -1 | tr -d ' \r')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; print('nextBuildNumber',json.load(sys.stdin).get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
if ss -ltn | grep -q ":9596 "; then echo "port 9596 BUSY"; else echo "port 9596 FREE"; fi
echo "--- stress harness ---"; ls -l ~/nova-fox-mcp/stress-run.mjs ~/nova-fox-mcp/stress-README.md 2>&1; ls ~/nova-fox-mcp/stress-runs/ 2>/dev/null | tail -3
echo "--- wiki sync ---"; ls -l ~/wikibox-repo/nova-fox/wiki-sync.py 2>&1
echo "--- awsbox BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/*/nova-fox.phext ~/fox-phext-launch/site/assets/*/manifest.json ~/fox-phext-launch/site/assets/cover.jpg 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo SLOT_VARIANTS:; ls ~/fox-phext-launch/site/variants/ 2>/dev/null; for d in ~/fox-phext-launch/site/variants/*/; do echo "$d $(find $d -type f | wc -l)"; done; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo
echo "=== RECON DONE ==="
