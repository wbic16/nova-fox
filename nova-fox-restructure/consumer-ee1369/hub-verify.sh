#!/bin/bash
set +e
echo "=== CONSUMER EE1369 FINAL VERIFY (gate FAIL; nothing staged) ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -1
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -5
echo "demo75_untracked_present=$(ls -d builds/demo75 2>/dev/null)"
echo "demo75_unit_rerun:"
cd builds/demo75 && node test3.mjs 2>&1 | grep -E "passed|failed" | tail -2; cd ~/nf-repo
echo "--- awsbox slot unchanged (expect EE1361 staged) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/ | grep bak' 2>&1; echo "aws_exit=$?"
echo "--- webroot live (expect EE1361) ---"
timeout 30 curl -s https://fox.phext.io/ -o /tmp/webroot-final.html -w "webroot_http=%{http_code}\n"; grep -o "NF_SHIP_EE:[0-9]*" /tmp/webroot-final.html | sort | uniq -c; sha256sum /tmp/webroot-final.html
echo "=== VERIFY DONE ==="
