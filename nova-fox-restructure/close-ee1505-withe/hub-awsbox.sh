#!/bin/bash
set +e
echo "=== CLOSE EE1505 WITHE AWSBOX VIA HUB START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "hub_host=$(hostname)"
cat > /tmp/awsbox-close-ee1505.sh <<'AWSEOF'
#!/bin/bash
set +e
echo "awsbox_host=$(hostname)"
echo "now=$(date -Is)"
echo "--- 4 STAGING ~/fox-phext-launch/site/ ---"
cd ~/fox-phext-launch/site || exit 1
pwd
sha256sum nova-fox-full.html index.html
echo "full_NF1504_count=$(grep -o 'NF_SHIP_EE:1504' nova-fox-full.html | wc -l)"
echo "index_NF1504_count=$(grep -o 'NF_SHIP_EE:1504' index.html | wc -l)"
echo "full_all_NF_tokens:"
grep -o "NF_SHIP_EE:[0-9]*" nova-fox-full.html | sort | uniq -c
echo "index_all_NF_tokens:"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "staging_assets_1504_files=$(find assets/1504 -type f 2>/dev/null | wc -l)"
ls assets/ 2>&1
echo "--- 5 WEBROOT /sites/web/fox.phext.io/ ---"
ls -ld /sites/web/fox.phext.io/ 2>&1
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1
echo "webroot_index_NF1504_count=$(grep -o 'NF_SHIP_EE:1504' /sites/web/fox.phext.io/index.html 2>/dev/null | wc -l)"
echo "webroot_full_NF1504_count=$(grep -o 'NF_SHIP_EE:1504' /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | wc -l)"
echo "webroot_index_all_NF_tokens:"
grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c
echo "webroot_full_all_NF_tokens:"
grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | sort | uniq -c
echo "webroot_assets_listing:"
ls /sites/web/fox.phext.io/assets/ 2>&1
echo "webroot_assets_1504:"
ls -ld /sites/web/fox.phext.io/assets/1504 2>&1
echo "webroot_assets_1504_files=$(find /sites/web/fox.phext.io/assets/1504 -type f 2>/dev/null | wc -l)"
AWSEOF
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' < /tmp/awsbox-close-ee1505.sh 2>&1
echo "aws_ssh_exit=$?"
echo "=== AWSBOX DONE ==="
