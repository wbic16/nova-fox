#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "tracked_dirty_count=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
echo "--- builds listing ---"
ls builds/ | sort
echo "--- demo77 status ---"
git status --porcelain -- builds/demo77; echo "demo77_status_exit=$?"
echo "--- demo77 stamp ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo77/index.html | sort | uniq -c
sha256sum builds/demo77/index.html builds/demo77/cdp_test3.mjs
echo "--- waitFor helper L230-250 ---"
sed -n '230,250p' builds/demo77/cdp_test3.mjs
echo "--- leg L940,985 ---"
sed -n '940,985p' builds/demo77/cdp_test3.mjs
echo "=== RECON DONE ==="
