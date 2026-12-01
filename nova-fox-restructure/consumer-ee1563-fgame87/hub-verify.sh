#!/bin/bash
set +e
echo "=== CONSUMER EE1563 POST-GATE-FAIL VERIFY ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "nf_repo_demo108_index_sha=$(sha256sum builds/demo108/index.html)"
echo "nf_repo_demo108_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo108/index.html | sort | uniq -c
echo "consumer_wt_status_count=$(git -C ~/nf-consumer-ee1563 status --porcelain | wc -l)"
echo "consumer_wt_head=$(git -C ~/nf-consumer-ee1563 rev-parse HEAD)"
echo "--- awsbox staging + webroot AFTER (must equal BEFORE: staging index f371a82f, full 248e3d16, NF 1562, assets top 1562; webroot index b40a1b7a, full b21f58f5, assets top 1532) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/ | tail -4; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -4' 2>&1 | grep -v cargo
echo "=== VERIFY DONE ==="
