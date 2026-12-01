#!/bin/bash
set +e
echo "=== CONSUMER EE1591 FINAL STATE (gate-blocked, nothing staged) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -1
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
git log --oneline -3
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo120_NF (must still be 1581, UNSTAMPED):"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo120/index.html | sort | uniq -c
echo "consumer_wt_status=$(git -C ~/nf-consumer-ee1591 status --porcelain | wc -l)"
echo "--- awsbox staging AFTER (must equal recon BEFORE: EE1581 slot) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/ | tail -3; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -3' 2>&1 | grep -v cargo
echo "=== FINAL STATE DONE ==="
