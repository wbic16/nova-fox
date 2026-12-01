#!/bin/bash
set +e
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1
echo "local_head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -3
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
grep -c "E2E-SUMMARY" /tmp/e2e72-console.txt; grep "E2E-SUMMARY" /tmp/e2e72-console.txt
grep -E "^.*FAIL " /tmp/e2e72-console.txt | head -20
echo "--- awsbox staging AFTER (read-only, must equal recon BEFORE) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/' 2>&1 | grep -v cargo
echo "=== VERIFY DONE ==="
