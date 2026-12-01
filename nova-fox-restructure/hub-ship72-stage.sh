#!/bin/bash
set +e
echo "=== STAGE LEG VERIFY START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-gfix || { echo "NO_NF_GFIX"; exit 1; }
echo "branch=$(git branch --show-current) HEAD=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo:"; git ls-remote origin exo
echo "origin_exo=$(git rev-parse origin/exo)"
echo "status_porcelain:"; git status --porcelain | head -20
echo "=== BUILT FILES demo72 ==="
cd ~/nf-gfix/builds/demo72 || exit 1
ls -la index.html lite.html
sha256sum index.html lite.html
echo "index_size=$(stat -c %s index.html) lite_size=$(stat -c %s lite.html)"
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
echo "index_1315=$(grep -o 'NF_SHIP_EE:1315' index.html | wc -l) lite_1315=$(grep -o 'NF_SHIP_EE:1315' lite.html | wc -l)"
echo "title_full:"; grep -o "<title>[^<]*</title>" index.html | head -2
echo "title_lite:"; grep -o "<title>[^<]*</title>" lite.html | head -2
echo "assets_list:"; ls assets/
echo "assets_1319_count=$(ls assets/1319 2>/dev/null | wc -l)"
ls assets/1319 2>/dev/null
sha256sum assets/1319/nova-fox.phext assets/1319/nova-fox.phext.gz assets/1319/manifest.json 2>/dev/null
echo "cover:"; ls -la assets/cover.jpg; sha256sum assets/cover.jpg
echo "=== AWSBOX STAGING CURRENT ==="
cat > /tmp/awsbox-check-stage.sh <<'AWSEOF'
#!/bin/bash
set +e
echo "awsbox_now=$(date -Is)"
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "FILE $f"; sha256sum "$f"; stat -c '%s %y' "$f"
  grep -o 'NF_SHIP_EE:[0-9]*' "$f" | sort | uniq -c
  grep -o '<title>[^<]*</title>' "$f" | head -1
done
echo "assets_dirs:"; ls ~/fox-phext-launch/site/assets/ 2>&1
echo "assets_1319_exists:"; ls ~/fox-phext-launch/site/assets/1319 2>&1 | head -50
echo "assets_1319_count=$(ls ~/fox-phext-launch/site/assets/1319 2>/dev/null | wc -l)"
ls -la ~/fox-phext-launch/site/ 2>&1 | head -40
AWSEOF
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-check-stage.sh 2>&1
echo "awsbox_exit=$?"
echo "=== DONE VERIFY ==="
