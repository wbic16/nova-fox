#!/bin/bash
set +e
echo "=== CONSUMER EE1701 STAGE ==="
SHIP_EE=$(cat /tmp/ship-ee1701-ee.txt); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-ship-ee$SHIP_EE/builds/demo160 || exit 1
echo "=== HUB BUILT HASHES ==="
sha256sum index.html lite.html assets/cover.jpg
sha256sum assets/$SHIP_EE/nova-fox.phext assets/$SHIP_EE/nova-fox.phext.gz assets/$SHIP_EE/manifest.json
echo "assets_files=$(find assets/$SHIP_EE -type f | wc -l)"
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
echo "=== WEBROOT BEFORE ==="
timeout 60 ssh $SSHOPTS $AWS 'sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls ~/fox-phext-launch/site/variants/ 2>/dev/null' 2>&1 | grep -v cargo
timeout 60 ssh $SSHOPTS $AWS "mkdir -p ~/fox-phext-launch/site/assets/$SHIP_EE" 2>&1 | grep -v cargo; echo "mkdir_done"
timeout 120 scp $SSHOPTS lite.html $AWS:fox-phext-launch/site/index.html 2>&1 | grep -v cargo; echo "scp_lite_done"
timeout 300 scp $SSHOPTS index.html $AWS:fox-phext-launch/site/nova-fox-full.html 2>&1 | grep -v cargo; echo "scp_full_done"
timeout 300 scp -r $SSHOPTS assets/$SHIP_EE/. $AWS:fox-phext-launch/site/assets/$SHIP_EE/ 2>&1 | grep -v cargo; echo "scp_assets_done"
timeout 120 scp $SSHOPTS assets/cover.jpg $AWS:fox-phext-launch/site/assets/cover.jpg 2>&1 | grep -v cargo; echo "scp_cover_done"
echo "NOTE: variants duty SUSPENDED (EE ~1694) - variants/ in slot NOT touched this window"
cat > /tmp/awsbox-verify-ee1701.sh <<AWSEOF
#!/bin/bash
set +e
SHIP_EE=$SHIP_EE
cd ~/fox-phext-launch/site || exit 1
echo "fullUrl_before=\$(grep -o '\"fullUrl\": \"[^\"]*\"' index.html)"
sed -i 's/"fullUrl": "index.html"/"fullUrl": "nova-fox-full.html"/' index.html
echo "fullUrl_after=\$(grep -o '\"fullUrl\": \"[^\"]*\"' index.html)"
echo "packageUrl=\$(grep -o '\"packageUrl\": \"[^\"]*\"' index.html)"
for p in assets/cover.jpg assets/\$SHIP_EE/nova-fox.phext.gz nova-fox-full.html index.html assets/\$SHIP_EE/manifest.json assets/\$SHIP_EE/nova-fox.phext; do
  if [ -f "\$p" ]; then echo "RESOLVES \$p"; else echo "MISSING \$p"; fi
done
echo "assets_files=\$(find assets/\$SHIP_EE -type f | wc -l)"
echo "=== SLOT HASHES ==="
sha256sum index.html nova-fox-full.html assets/\$SHIP_EE/nova-fox.phext assets/\$SHIP_EE/nova-fox.phext.gz assets/\$SHIP_EE/manifest.json assets/cover.jpg
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
grep -o '<title>[^<]*</title>' nova-fox-full.html | head -1
ls variants/ 2>/dev/null
sha256sum ~/fox-phext-launch/install.sh
echo "=== WEBROOT AFTER (must equal BEFORE) ==="
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null
AWSEOF
timeout 180 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify-ee1701.sh 2>&1 | grep -v cargo; echo "awsbox_verify_done"
echo "=== STAGE DONE ==="
