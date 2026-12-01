#!/bin/bash
set +e
echo "=== CONSUMER EE1701 FINALIZE (no-ship path) ==="
rm -rf ~/nf-repo/builds/demo160; echo "materialize_cleanup=$?"
cd ~/nf-repo; git fetch origin 2>&1 | tail -1
echo "origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "nfrepo_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null' 2>&1 | grep -v cargo
echo "=== FINALIZE DONE ==="
