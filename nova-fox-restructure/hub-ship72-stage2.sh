#!/bin/bash
set +e
echo "=== STAGE LEG UNIT + STAGE START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-gfix/builds/demo72 || exit 1
echo "=== UNIT ==="
node test3.mjs > /tmp/ship72-stage-unit.txt 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/ship72-stage-unit.txt | tail -5
tail -5 /tmp/ship72-stage-unit.txt
if [ "$(grep -c '1093 passed' /tmp/ship72-stage-unit.txt)" = "0" ]; then echo "STOP_UNIT_NOT_1093"; cat /tmp/ship72-stage-unit.txt | tail -20; exit 10; fi
echo "UNIT_OK_1093"
echo "=== PRE-STAGE HASHES HUB ==="
sha256sum index.html lite.html assets/cover.jpg
sha256sum assets/1319/nova-fox.phext assets/1319/nova-fox.phext.gz assets/1319/manifest.json
echo "assets_1319_count=$(ls assets/1319 | wc -l)"
echo "=== STAGE VIA HUB->AWSBOX ==="
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
# ensure remote dir
timeout 60 ssh $SSHOPTS $AWS 'mkdir -p ~/fox-phext-launch/site/assets/1319' 2>&1; echo "mkdir_exit=$?"
# copy lite -> index.html
timeout 120 scp $SSHOPTS lite.html $AWS:fox-phext-launch/site/index.html 2>&1; echo "scp_lite_exit=$?"
timeout 300 scp $SSHOPTS index.html $AWS:fox-phext-launch/site/nova-fox-full.html 2>&1; echo "scp_full_exit=$?"
timeout 300 scp -r $SSHOPTS assets/1319/. $AWS:fox-phext-launch/site/assets/1319/ 2>&1; echo "scp_assets_exit=$?"
timeout 120 scp $SSHOPTS assets/cover.jpg $AWS:fox-phext-launch/site/assets/cover.jpg 2>&1; echo "scp_cover_exit=$?"
echo "=== POST-STAGE VERIFY AWSBOX ==="
cat > /tmp/awsbox-verify-stage.sh <<'AWSEOF'
#!/bin/bash
set +e
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "FILE $f"; sha256sum "$f"; stat -c '%s %y' "$f"
  grep -o 'NF_SHIP_EE:[0-9]*' "$f" | sort | uniq -c
  grep -o '<title>[^<]*</title>' "$f" | head -1
done
echo "assets_1319_count=$(ls ~/fox-phext-launch/site/assets/1319 2>/dev/null | wc -l)"
ls ~/fox-phext-launch/site/assets/1319
sha256sum ~/fox-phext-launch/site/assets/1319/nova-fox.phext ~/fox-phext-launch/site/assets/1319/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1319/manifest.json ~/fox-phext-launch/site/assets/cover.jpg
echo "cover_size=$(stat -c %s ~/fox-phext-launch/site/assets/cover.jpg)"
grep -o 'NF_SHIP_EE:[0-9]*' ~/fox-phext-launch/site/assets/1319/manifest.json | sort | uniq -c || true
AWSEOF
timeout 60 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify-stage.sh 2>&1; echo "awsbox_verify_exit=$?"
echo "=== DONE STAGE ==="
