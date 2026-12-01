#!/bin/bash
set +e
echo "=== SHIP73 STAGE FIX (assets mkdir + copy + verify) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
SHIP_EE=1333
SRC=~/nf-stage73-pristine/builds/demo73
cd $SRC || exit 1
echo "pristine_head=$(git -C ~/nf-stage73-pristine rev-parse HEAD) status=$(git -C ~/nf-stage73-pristine status --porcelain | wc -l)"
AWS="wbic16@100.78.221.38"
SSHOPTS="-o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new"
timeout 60 ssh $SSHOPTS $AWS "mkdir -p ~/fox-phext-launch/site/assets/$SHIP_EE/music" </dev/null 2>&1; echo "mkdir_exit=$?"
timeout 300 scp -r $SSHOPTS assets/$SHIP_EE/. $AWS:fox-phext-launch/site/assets/$SHIP_EE/ 2>&1; echo "scp_assets_exit=$?"
cat > /tmp/awsbox-verify73b.sh <<'AWSEOF'
#!/bin/bash
set +e
S=~/fox-phext-launch/site
cd $S/assets/1333 && sha256sum -c /tmp/stage73-1333.sha256 > /tmp/stage73-check.txt 2>&1; echo "manifest_check_exit=$?"
echo "assets_ok=$(grep -c ': OK' /tmp/stage73-check.txt) assets_total=$(wc -l < /tmp/stage73-check.txt)"
grep -v ': OK' /tmp/stage73-check.txt || true
echo "assets_1333_count=$(find $S/assets/1333 -type f | wc -l)"
echo "assets_1333_music_count=$(find $S/assets/1333/music -type f | wc -l)"
echo "slot_count_after=$(find $S -type f | wc -l)"
echo "index_sha:"; sha256sum $S/index.html
echo "full_sha:"; sha256sum $S/nova-fox-full.html
echo "cover_sha:"; sha256sum $S/assets/cover.jpg
ls $S/assets/
AWSEOF
timeout 120 ssh $SSHOPTS $AWS 'bash -s' < /tmp/awsbox-verify73b.sh 2>&1; echo "verify_exit=$?"
echo "=== DONE STAGE FIX ==="
