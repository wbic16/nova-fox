#!/bin/bash
set +e
echo "=== CONSUMER EE1424 GATE-FAIL CLEANUP + VERIFY ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- failed check context in #78 console ---"
grep -n -B6 -A4 "slope probe crosses" /tmp/e2e78-console.txt | head -60
grep -n "E2E-SUMMARY" /tmp/e2e78-console.txt
grep -c "monster contact drops HP" /tmp/e2e78-console.txt; grep -n "monster contact drops HP" /tmp/e2e78-console.txt
cd ~/nf-repo || exit 1
echo "head_before_cleanup=$(git rev-parse HEAD)"
rm -rf builds/demo85; echo "rm_demo85_exit=$?"
ls -d builds/demo85 2>&1
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -10
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo) lsremote=$(git ls-remote origin exo)"
echo "--- awsbox staging + webroot AFTER (read-only; must equal BEFORE) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; ls ~/fox-phext-launch/site/assets/ | tail -3; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ | tail -3' 2>&1 | grep -v cargo
echo "=== CLEANUP DONE ==="
