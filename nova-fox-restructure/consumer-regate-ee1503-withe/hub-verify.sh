#!/bin/bash
set +e
echo "=== CONSUMER WITHE RE-GATE POST-SHIP VERIFY + GATE-TREE CLEANUP ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
SHIP_EE=$(cat /tmp/ship-regatewithe-ee.txt 2>/dev/null); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
rm -rf builds/demo97; echo "rm_demo97_exit=$?"
ls -d builds/demo97 2>&1
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -10
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "nf_repo_demo96_index_sha=$(sha256sum builds/demo96/index.html)"
echo "nf_repo_demo96_NF:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
echo "ship_wt_status_count=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "--- awsbox staging AFTER (final read-back) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; ls ~/fox-phext-launch/site/assets/ | tail -6; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -6' 2>&1 | grep -v cargo
echo "=== VERIFY DONE ==="
