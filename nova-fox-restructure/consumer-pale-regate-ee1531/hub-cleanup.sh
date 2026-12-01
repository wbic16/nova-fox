#!/bin/bash
set +e
echo "=== CONSUMER PALE REGATE GATE-FAIL CLEANUP START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
rm -rf builds/demo100; echo "rm_demo100_exit=$?"
ls -d builds/demo100 2>&1
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -10
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "demo99_index_sha=$(sha256sum builds/demo99/index.html)"
echo "demo99_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
ls -d ~/nf-ship-ee* 2>/dev/null | tail -3
echo "--- awsbox staging + webroot AFTER GATE FAIL (must equal BEFORE) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; ls ~/fox-phext-launch/site/assets/ | tail -4; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -4' 2>&1 | grep -v cargo
echo "=== CLEANUP DONE ==="
