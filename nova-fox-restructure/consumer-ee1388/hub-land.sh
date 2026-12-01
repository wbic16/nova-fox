#!/bin/bash
set +e
echo "=== CONSUMER EE1388 LAND LADDER FIX START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
git -C ~/nf-ladderfix diff HEAD^ HEAD -- builds/demo77/cdp_test3.mjs > /tmp/ladder1388.patch; echo "patch_exit=$?"; wc -l /tmp/ladder1388.patch
git apply --check /tmp/ladder1388.patch 2>&1; echo "apply_check_exit=$?"
if [ $? -ne 0 ] && false; then :; fi
git apply --check /tmp/ladder1388.patch; AC=$?
if [ "$AC" != "0" ]; then echo "APPLY_CHECK_FAILED STOP"; exit 3; fi
git apply /tmp/ladder1388.patch 2>&1; echo "apply_exit=$?"
echo "result_sha=$(sha256sum builds/demo77/cdp_test3.mjs)"
git add builds/demo77/cdp_test3.mjs
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo77 harness: consumer landing of ladder delta fix 354a901 (EE 1386)" 2>&1 | tail -3
echo "landing_commit=$(git rev-parse HEAD)"
git show --stat HEAD | head -12
echo "=== LAND DONE ==="
