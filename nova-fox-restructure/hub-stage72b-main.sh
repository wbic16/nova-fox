#!/bin/bash
set +e
echo "=== STAGE72B MAIN START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
COMMIT=e12f0bf964ae4b59672696cc2ea9ff6f7e444820
EXP_LITE=a4c314c5541729dff4639611d95c1182a6ab2e250b1596c6270e934ae668a067
EXP_FULL=5371e10a539716402c8a84fa171c54c9c5631a7ad8ed5fff68bb7f368bc51769
EXP_COVER=4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb

echo "=== PRISTINE WORKTREE ==="
if [ -d ~/nf-stage72-pristine ]; then echo "pristine_dir_exists_reusing"; else
  git -C ~/nf-gfix worktree add --detach ~/nf-stage72-pristine $COMMIT 2>&1; echo "worktree_add_exit=$?"
fi
cd ~/nf-stage72-pristine || { echo "STOP_NO_PRISTINE"; exit 1; }
echo "pristine_head=$(git rev-parse HEAD)"
echo "pristine_status_count=$(git status --porcelain | wc -l)"
git status --porcelain | head
SRC=~/nf-stage72-pristine/builds/demo72
cd $SRC || { echo "STOP_NO_DEMO72"; exit 1; }
echo "=== SOURCE VERIFY (pre-copy, brief hashes) ==="
ls -la lite.html index.html assets/cover.jpg
echo "lite_size=$(stat -c %s lite.html) full_size=$(stat -c %s index.html) cover_size=$(stat -c %s assets/cover.jpg)"
H_LITE=$(sha256sum lite.html | cut -d' ' -f1); H_FULL=$(sha256sum index.html | cut -d' ' -f1); H_COVER=$(sha256sum assets/cover.jpg | cut -d' ' -f1)
echo "src_lite_sha256=$H_LITE"
echo "src_full_sha256=$H_FULL"
echo "src_cover_sha256=$H_COVER"
[ "$H_LITE" = "$EXP_LITE" ] || { echo "STOP_LITE_HASH_MISMATCH"; exit 2; }
[ "$H_FULL" = "$EXP_FULL" ] || { echo "STOP_FULL_HASH_MISMATCH"; exit 2; }
[ "$H_COVER" = "$EXP_COVER" ] || { echo "STOP_COVER_HASH_MISMATCH"; exit 2; }
[ "$(stat -c %s lite.html)" = "10870" ] || { echo "STOP_LITE_SIZE"; exit 2; }
[ "$(stat -c %s index.html)" = "6065172" ] || { echo "STOP_FULL_SIZE"; exit 2; }
[ "$(stat -c %s assets/cover.jpg)" = "622811" ] || { echo "STOP_COVER_SIZE"; exit 2; }
echo "SOURCE_MAIN_OK"
echo "assets1319_file_count=$(find assets/1319 -type f | wc -l)"
[ "$(find assets/1319 -type f | wc -l)" = "40" ] || { echo "STOP_ASSETS_COUNT"; exit 2; }
(cd assets/1319 && find . -type f | sort | xargs sha256sum) > /tmp/stage72b-1319.sha256
cat /tmp/stage72b-1319.sha256
echo "src_NF_lite:"; grep -o 'NF_SHIP_EE:[0-9]*' lite.html | sort | uniq -c
echo "src_NF_full:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "src_title_full:"; grep -o '<title>[^<]*</title>' index.html | head -1

AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"

echo "=== AWSBOX BACKUP CURRENT SLOT WHOLE ==="
cat > /tmp/awsbox-backup72b.sh <<'AWSEOF'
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
timeout 300 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-backup72b.sh 2>&1; echo "backup_leg_exit=$?"

echo "=== STAGE FROM PRISTINE ==="
timeout 120 scp $SSHOPTS lite.html $AWS:fox-phext-launch/site/index.html 2>&1; echo "scp_lite_exit=$?"
timeout 300 scp $SSHOPTS index.html $AWS:fox-phext-launch/site/nova-fox-full.html 2>&1; echo "scp_full_exit=$?"
timeout 300 scp -r $SSHOPTS assets/1319/. $AWS:fox-phext-launch/site/assets/1319/ 2>&1; echo "scp_assets_exit=$?"
timeout 120 scp $SSHOPTS assets/cover.jpg $AWS:fox-phext-launch/site/assets/cover.jpg 2>&1; echo "scp_cover_exit=$?"
timeout 60 scp $SSHOPTS /tmp/stage72b-1319.sha256 $AWS:/tmp/stage72b-1319.sha256 2>&1; echo "scp_manifest_exit=$?"

echo "=== POST-STAGE VERIFY AWSBOX ==="
cat > /tmp/awsbox-verify72b.sh <<'AWSEOF'
#!/bin/bash
set +e
S=~/fox-phext-launch/site
echo "staged_index:"; sha256sum $S/index.html; stat -c '%s' $S/index.html
grep -o 'NF_SHIP_EE:[0-9]*' $S/index.html | sort | uniq -c
grep -o '<title>[^<]*</title>' $S/index.html | head -1
echo "staged_full:"; sha256sum $S/nova-fox-full.html; stat -c '%s' $S/nova-fox-full.html
grep -o 'NF_SHIP_EE:[0-9]*' $S/nova-fox-full.html | sort | uniq -c
grep -o '<title>[^<]*</title>' $S/nova-fox-full.html | head -1
echo "staged_cover_assets:"; sha256sum $S/assets/cover.jpg; stat -c '%s' $S/assets/cover.jpg
echo "--- assets/1319 manifest check ---"
cd $S/assets/1319 && sha256sum -c /tmp/stage72b-1319.sha256 > /tmp/stage72b-check.txt 2>&1; echo "manifest_check_exit=$?"
echo "assets1319_ok=$(grep -c ': OK' /tmp/stage72b-check.txt) assets1319_total=$(wc -l < /tmp/stage72b-check.txt)"
grep -v ': OK' /tmp/stage72b-check.txt || true
echo "assets_1306_count=$(find $S/assets/1306 -type f | wc -l)"
echo "assets_1319_count=$(find $S/assets/1319 -type f | wc -l)"
echo "slot_count_after=$(find $S -type f | wc -l)"
ls $S/assets/
AWSEOF
timeout 120 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify72b.sh 2>&1; echo "verify_leg_exit=$?"
echo "=== WEBROOT READ-ONLY RECHECK (hub curl, no write) ==="
curl -s --max-time 20 https://fox.phext.io/ -o /tmp/foxwebroot-after.html; echo "curl_exit=$?"
sha256sum /tmp/foxwebroot-after.html; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/foxwebroot-after.html | sort | uniq -c
echo "=== DONE STAGE72B ==="
