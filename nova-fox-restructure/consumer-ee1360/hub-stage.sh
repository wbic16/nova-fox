#!/bin/bash
set +e
echo "=== SHIP EE1361 STAGE START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-ship-ee1360/builds/demo73 || exit 1
echo "head=$(git -C ~/nf-ship-ee1360 rev-parse HEAD)"
echo "=== HUB BUILT HASHES ==="
sha256sum index.html lite.html assets/cover.jpg
sha256sum assets/1361/nova-fox.phext assets/1361/nova-fox.phext.gz assets/1361/manifest.json
echo "assets_1361_count=$(ls assets/1361 | wc -l) files_recursive=$(find assets/1361 -type f | wc -l)"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
timeout 60 ssh $SSHOPTS $AWS 'mkdir -p ~/fox-phext-launch/site/assets/1361' 2>&1; echo "mkdir_exit=$?"
timeout 120 scp $SSHOPTS lite.html $AWS:fox-phext-launch/site/index.html 2>&1; echo "scp_lite_exit=$?"
timeout 300 scp $SSHOPTS index.html $AWS:fox-phext-launch/site/nova-fox-full.html 2>&1; echo "scp_full_exit=$?"
timeout 300 scp -r $SSHOPTS assets/1361/. $AWS:fox-phext-launch/site/assets/1361/ 2>&1; echo "scp_assets_exit=$?"
timeout 120 scp $SSHOPTS assets/cover.jpg $AWS:fox-phext-launch/site/assets/cover.jpg 2>&1; echo "scp_cover_exit=$?"
echo "=== POST-STAGE VERIFY AWSBOX ==="
cat > /tmp/awsbox-verify-1361.sh <<'AWSEOF'
#!/bin/bash
set +e
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "FILE $f"; sha256sum "$f"; stat -c '%s %y' "$f"
  grep -o 'NF_SHIP_EE:[0-9]*' "$f" | sort | uniq -c
  grep -o '<title>[^<]*</title>' "$f" | head -1
done
echo "assets_1361_count=$(ls ~/fox-phext-launch/site/assets/1361 2>/dev/null | wc -l) files_recursive=$(find ~/fox-phext-launch/site/assets/1361 -type f 2>/dev/null | wc -l)"
sha256sum ~/fox-phext-launch/site/assets/1361/nova-fox.phext ~/fox-phext-launch/site/assets/1361/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1361/manifest.json ~/fox-phext-launch/site/assets/cover.jpg
AWSEOF
timeout 60 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify-1361.sh 2>&1; echo "awsbox_verify_exit=$?"
echo "=== STAGE DONE ==="
