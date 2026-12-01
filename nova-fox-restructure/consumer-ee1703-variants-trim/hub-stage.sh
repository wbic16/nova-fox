#!/bin/bash
set +e
echo "=== CONSUMER EE1703 STAGE (variants trim ship) ==="
SHIP_EE=$(cat /tmp/ship-ee1703-ee.txt); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-ship-ee$SHIP_EE/builds/demo162 || exit 1
echo "=== HUB BUILT HASHES ==="
sha256sum index.html lite.html assets/cover.jpg
sha256sum assets/$SHIP_EE/nova-fox.phext assets/$SHIP_EE/nova-fox.phext.gz assets/$SHIP_EE/manifest.json
echo "assets_files=$(find assets/$SHIP_EE -type f | wc -l)"
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
echo "=== WEBROOT BEFORE ==="
timeout 60 ssh $SSHOPTS $AWS 'sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; echo SLOT_VARIANTS_BEFORE:; ls ~/fox-phext-launch/site/variants/' 2>&1 | grep -v cargo
timeout 60 ssh $SSHOPTS $AWS "mkdir -p ~/fox-phext-launch/site/assets/$SHIP_EE" 2>&1 | grep -v cargo; echo "mkdir_done"
timeout 120 scp $SSHOPTS lite.html $AWS:fox-phext-launch/site/index.html 2>&1 | grep -v cargo; echo "scp_lite_done"
timeout 300 scp $SSHOPTS index.html $AWS:fox-phext-launch/site/nova-fox-full.html 2>&1 | grep -v cargo; echo "scp_full_done"
timeout 300 scp -r $SSHOPTS assets/$SHIP_EE/. $AWS:fox-phext-launch/site/assets/$SHIP_EE/ 2>&1 | grep -v cargo; echo "scp_assets_done"
timeout 120 scp $SSHOPTS assets/cover.jpg $AWS:fox-phext-launch/site/assets/cover.jpg 2>&1 | grep -v cargo; echo "scp_cover_done"
echo "=== STAGE VARIANTS TRIM: slot keeps ONLY 1405 + 1659 (from hub archive, bytes untouched) ==="
for ee in 1405 1659; do
  echo "variant $ee hub_files=$(find ~/nf-variants/$ee -type f | wc -l)"
  timeout 60 ssh $SSHOPTS $AWS "mkdir -p ~/fox-phext-launch/site/variants/$ee" 2>&1 | grep -v cargo
  timeout 600 scp -r $SSHOPTS ~/nf-variants/$ee/. $AWS:fox-phext-launch/site/variants/$ee/ 2>&1 | grep -v cargo; echo "scp_variant_${ee}_done"
done
timeout 60 ssh $SSHOPTS $AWS "rm -rf ~/fox-phext-launch/site/variants/1458 ~/fox-phext-launch/site/variants/1562 ~/fox-phext-launch/site/variants/1578 ~/fox-phext-launch/site/variants/1581 ~/fox-phext-launch/site/variants/1598 ~/fox-phext-launch/site/variants/1603 ~/fox-phext-launch/site/variants/1616 ~/fox-phext-launch/site/variants/1621 ~/fox-phext-launch/site/variants/1630" 2>&1 | grep -v cargo; echo "rm_unlisted_slot_variants_done"
echo "hub archive still:"; ls ~/nf-variants/ | grep -E '^[0-9]+$' | sort -n | tr '\n' ' '; echo; sha256sum ~/nf-variants/manifest.json ~/nf-variants/fragments.json
cat > /tmp/awsbox-verify-ee1703.sh <<AWSEOF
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
echo "=== SLOT VARIANTS AFTER TRIM ==="
ls variants/
for ee in 1405 1659; do
  echo "variant \$ee files=\$(find variants/\$ee -type f 2>/dev/null | wc -l) index_sha=\$(sha256sum variants/\$ee/index.html 2>/dev/null | cut -d' ' -f1) full_sha=\$(sha256sum variants/\$ee/nova-fox-full.html 2>/dev/null | cut -d' ' -f1)"
done
sha256sum ~/fox-phext-launch/install.sh
echo "=== WEBROOT AFTER (must equal BEFORE) ==="
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null
AWSEOF
timeout 180 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify-ee1703.sh 2>&1 | grep -v cargo; echo "awsbox_verify_done"
echo "=== HUB VARIANT HASHES (for slot comparison) ==="
for ee in 1405 1659; do echo "variant $ee index_sha=$(sha256sum ~/nf-variants/$ee/index.html | cut -d' ' -f1) full_sha=$(sha256sum ~/nf-variants/$ee/nova-fox-full.html | cut -d' ' -f1)"; done
echo "=== STAGE DONE ==="
