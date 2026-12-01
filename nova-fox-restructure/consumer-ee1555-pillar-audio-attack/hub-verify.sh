#!/bin/bash
set +e
echo "=== CONSUMER EE1555 POST-GATE-FAIL VERIFY START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -1
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "demo105_index_sha=$(sha256sum builds/demo105/index.html)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo105/index.html | sort | uniq -c
echo "consumer_wt_status=$(git -C ~/nf-consumer-ee1555 status --porcelain | wc -l) consumer_wt_head=$(git -C ~/nf-consumer-ee1555 rev-parse HEAD)"
echo "feature_branches_kept: audio=$(git ls-remote origin ee1551-audio-cues) attack=$(git ls-remote origin ee1551-attack-anim)"
echo "--- e2e113 console failure context ---"
grep -B2 -A2 "FAIL" /tmp/e2e113-console.txt | head -40
grep -E "E2E-SUMMARY" /tmp/e2e113-console.txt
echo "--- awsbox staging + webroot AFTER (must equal BEFORE) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/ | tail -3; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -3' 2>&1 | grep -v cargo
echo "=== VERIFY DONE ==="
