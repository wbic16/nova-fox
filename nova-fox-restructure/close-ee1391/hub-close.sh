#!/bin/bash
set +e
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git log --oneline -4
echo "--- REBASE-NEEDED grep in log ---"
grep -c "REBASE-NEEDED" ~/nf-repo/builds/demo77/*.md 2>/dev/null; echo "grep_done"
echo "--- staging via awsbox ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/1390/ | wc -l' 2>&1; echo "aws_exit=$?"
echo "=== CLOSE RECON DONE ==="
