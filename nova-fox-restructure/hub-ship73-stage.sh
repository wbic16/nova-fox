#!/bin/bash
set +e
echo "=== SHIP73 STAGE START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
COMMIT=0cd784f5a0fea762f837b2e11f7fcfee3ded7f5d
SHIP_EE=1333
echo "=== PRISTINE WORKTREE ==="
if [ -d ~/nf-stage73-pristine ]; then git -C ~/nf-repo worktree remove --force ~/nf-stage73-pristine 2>&1; fi
git -C ~/nf-repo worktree add --detach ~/nf-stage73-pristine $COMMIT 2>&1; echo "worktree_add_exit=$?"
cd ~/nf-stage73-pristine || { echo "STOP_NO_PRISTINE"; exit 1; }
echo "pristine_head=$(git rev-parse HEAD)"
echo "pristine_status_count=$(git status --porcelain | wc -l)"
SRC=~/nf-stage73-pristine/builds/demo73
cd $SRC || { echo "STOP_NO_DEMO73"; exit 1; }
echo "=== SOURCE HASHES ==="
H_LITE=$(sha256sum lite.html | cut -d' ' -f1); H_FULL=$(sha256sum index.html | cut -d' ' -f1); H_COVER=$(sha256sum assets/cover.jpg | cut -d' ' -f1)
echo "src_lite_sha256=$H_LITE size=$(stat -c %s lite.html)"
echo "src_full_sha256=$H_FULL size=$(stat -c %s index.html)"
echo "src_cover_sha256=$H_COVER size=$(stat -c %s assets/cover.jpg)"
echo "src_NF_lite:"; grep -o 'NF_SHIP_EE:[0-9]*' lite.html | sort | uniq -c
echo "src_NF_full:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "src_title_full:"; grep -o '<title>[^<]*</title>' index.html | head -1
echo "assets1333_file_count=$(find assets/$SHIP_EE -type f | wc -l)"
echo "assets1333_music_count=$(find assets/$SHIP_EE/music -type f | wc -l)"
(cd assets/$SHIP_EE && find . -type f | sort | xargs sha256sum) > /tmp/stage73-1333.sha256
wc -l /tmp/stage73-1333.sha256

AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"

echo "=== AWSBOX BACKUP CURRENT SLOT WHOLE ==="
cat > /tmp/awsbox-backup73.sh <<'AWSEOF'
#!/bin/bash
set +e
TS=$(date +%Y%m%d%H%M%S)
BAK=~/fox-phext-launch/site.bak-ee1319-$TS
SLOT_COUNT=$(find ~/fox-phext-launch/site -type f | wc -l)
echo "slot_count_before=$SLOT_COUNT"
cp -a ~/fox-phext-launch/site "$BAK"; echo "cp_exit=$?"
BAK_COUNT=$(find "$BAK" -type f | wc -l)
echo "backup_path=$BAK"
echo "backup_count=$BAK_COUNT"
[ "$BAK_COUNT" = "$SLOT_COUNT" ] && echo "BACKUP_COUNT_MATCH" || echo "BACKUP_COUNT_MISMATCH"
AWSEOF
timeout 300 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-backup73.sh 2>&1; echo "backup_leg_exit=$?"

echo "=== STAGE FROM PRISTINE ==="
timeout 120 scp $SSHOPTS lite.html $AWS:fox-phext-launch/site/index.html 2>&1; echo "scp_lite_exit=$?"
timeout 300 scp $SSHOPTS index.html $AWS:fox-phext-launch/site/nova-fox-full.html 2>&1; echo "scp_full_exit=$?"
timeout 300 scp -r $SSHOPTS assets/$SHIP_EE/. $AWS:fox-phext-launch/site/assets/$SHIP_EE/ 2>&1; echo "scp_assets_exit=$?"
timeout 120 scp $SSHOPTS assets/cover.jpg $AWS:fox-phext-launch/site/assets/cover.jpg 2>&1; echo "scp_cover_exit=$?"
timeout 60 scp $SSHOPTS /tmp/stage73-1333.sha256 $AWS:/tmp/stage73-1333.sha256 2>&1; echo "scp_manifest_exit=$?"

echo "=== POST-STAGE VERIFY AWSBOX (every staged file) ==="
cat > /tmp/awsbox-verify73.sh <<AWSEOF
#!/bin/bash
set +e
S=~/fox-phext-launch/site
echo "staged_index:"; sha256sum \$S/index.html; stat -c '%s' \$S/index.html
[ "\$(sha256sum \$S/index.html | cut -d' ' -f1)" = "$H_LITE" ] && echo "INDEX_HASH_MATCH" || echo "INDEX_HASH_MISMATCH"
grep -o 'NF_SHIP_EE:[0-9]*' \$S/index.html | sort | uniq -c
echo "staged_full:"; sha256sum \$S/nova-fox-full.html; stat -c '%s' \$S/nova-fox-full.html
[ "\$(sha256sum \$S/nova-fox-full.html | cut -d' ' -f1)" = "$H_FULL" ] && echo "FULL_HASH_MATCH" || echo "FULL_HASH_MISMATCH"
grep -o 'NF_SHIP_EE:[0-9]*' \$S/nova-fox-full.html | sort | uniq -c
grep -o '<title>[^<]*</title>' \$S/nova-fox-full.html | head -1
echo "staged_cover:"; sha256sum \$S/assets/cover.jpg; stat -c '%s' \$S/assets/cover.jpg
[ "\$(sha256sum \$S/assets/cover.jpg | cut -d' ' -f1)" = "$H_COVER" ] && echo "COVER_HASH_MATCH" || echo "COVER_HASH_MISMATCH"
echo "--- assets/$SHIP_EE manifest check (every file) ---"
cd \$S/assets/$SHIP_EE && sha256sum -c /tmp/stage73-1333.sha256 > /tmp/stage73-check.txt 2>&1; echo "manifest_check_exit=\$?"
echo "assets_ok=\$(grep -c ': OK' /tmp/stage73-check.txt) assets_total=\$(wc -l < /tmp/stage73-check.txt)"
grep -v ': OK' /tmp/stage73-check.txt || true
echo "assets_1333_count=\$(find \$S/assets/$SHIP_EE -type f | wc -l)"
echo "assets_1333_music_count=\$(find \$S/assets/$SHIP_EE/music -type f | wc -l)"
echo "slot_count_after=\$(find \$S -type f | wc -l)"
ls \$S/assets/
AWSEOF
timeout 120 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify73.sh 2>&1; echo "verify_leg_exit=$?"
echo "=== WEBROOT READ-ONLY RECHECK (no write) ==="
curl -s --max-time 20 https://fox.phext.io/ -o /tmp/foxwebroot-after73.html; echo "curl_exit=$?"
sha256sum /tmp/foxwebroot-after73.html; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/foxwebroot-after73.html | sort | uniq -c
echo "=== DONE SHIP73 STAGE ==="
