#!/bin/bash
set +e
echo "=== CONSUMER EE1404 STAGE START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
SHIP_EE=$(cat /tmp/ship1404-ee.txt); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-ship-ee1404/builds/demo80 || exit 1
echo "=== HUB BUILT HASHES ==="
sha256sum index.html lite.html assets/cover.jpg
sha256sum assets/$SHIP_EE/nova-fox.phext assets/$SHIP_EE/nova-fox.phext.gz assets/$SHIP_EE/manifest.json
echo "assets_files=$(find assets/$SHIP_EE -type f | wc -l)"
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
echo "=== WEBROOT BEFORE ==="
timeout 60 ssh $SSHOPTS $AWS 'sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/' 2>&1 | grep -v cargo; echo "wb_before_exit=$?"
timeout 60 ssh $SSHOPTS $AWS "mkdir -p ~/fox-phext-launch/site/assets/$SHIP_EE" 2>&1 | grep -v cargo; echo "mkdir_exit=$?"
timeout 120 scp $SSHOPTS lite.html $AWS:fox-phext-launch/site/index.html 2>&1 | grep -v cargo; echo "scp_lite_pipeline_done"
timeout 300 scp $SSHOPTS index.html $AWS:fox-phext-launch/site/nova-fox-full.html 2>&1 | grep -v cargo; echo "scp_full_pipeline_done"
timeout 300 scp -r $SSHOPTS assets/$SHIP_EE/. $AWS:fox-phext-launch/site/assets/$SHIP_EE/ 2>&1 | grep -v cargo; echo "scp_assets_pipeline_done"
timeout 120 scp $SSHOPTS assets/cover.jpg $AWS:fox-phext-launch/site/assets/cover.jpg 2>&1 | grep -v cargo; echo "scp_cover_pipeline_done"
echo "=== SLOT URL VERIFICATION + fullUrl PATCH ==="
cat > /tmp/awsbox-verify-1404.sh <<AWSEOF
#!/bin/bash
set +e
SHIP_EE=$SHIP_EE
cd ~/fox-phext-launch/site || exit 1
echo "fullUrl_before=\$(grep -o '"fullUrl": "[^"]*"' index.html)"
echo "fullUrl_count=\$(grep -c '"fullUrl": "index.html"' index.html)"
sed -i 's/"fullUrl": "index.html"/"fullUrl": "nova-fox-full.html"/' index.html
echo "fullUrl_after=\$(grep -o '"fullUrl": "[^"]*"' index.html)"
echo "packageUrl=\$(grep -o '"packageUrl": "[^"]*"' index.html)"
echo "cover_src:"; grep -o 'src="assets/cover.jpg"' index.html | head -1
for p in assets/cover.jpg assets/\$SHIP_EE/nova-fox.phext.gz nova-fox-full.html index.html assets/\$SHIP_EE/manifest.json assets/\$SHIP_EE/nova-fox.phext; do
  if [ -f "\$p" ]; then echo "RESOLVES \$p"; else echo "MISSING \$p"; fi
done
echo "assets_files=\$(find assets/\$SHIP_EE -type f | wc -l)"
echo "=== SLOT HASHES ==="
sha256sum index.html nova-fox-full.html assets/\$SHIP_EE/nova-fox.phext assets/\$SHIP_EE/nova-fox.phext.gz assets/\$SHIP_EE/manifest.json assets/cover.jpg
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
grep -o '<title>[^<]*</title>' nova-fox-full.html | head -1
echo "=== WEBROOT AFTER (must equal BEFORE) ==="
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null
ls /sites/web/fox.phext.io/assets/
AWSEOF
timeout 60 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify-1404.sh 2>&1 | grep -v cargo; echo "awsbox_verify_pipeline_done"
echo "=== STAGE DONE ==="
