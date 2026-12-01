#!/bin/bash
set +e
echo "=== PRODUCER EE1642 BUILD demo147 (snapshot regen) + UNIT ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-producer-ee1642-doorfix/builds/demo147 || exit 1
echo "cdp_sha_before_build=$(sha256sum cdp_test3.mjs)"
echo "assets_dirs_before:"; ls assets/ 2>/dev/null
python3 build3.py > /tmp/p1642/build147-full.log 2>&1; echo "build_full_exit=$?"
tail -4 /tmp/p1642/build147-full.log
python3 build3.py --lite > /tmp/p1642/build147-lite.log 2>&1; echo "build_lite_exit=$?"
tail -4 /tmp/p1642/build147-lite.log
grep -i 'rule 6\|git-guard\|ignored' /tmp/p1642/build147-full.log /tmp/p1642/build147-lite.log | head -4
echo "assets_dirs_after:"; ls assets/ 2>/dev/null
echo "manifest_present=$([ -f assets/1630/manifest.json ] && echo YES || echo NO)"
echo "index_sha_after_build=$(sha256sum index.html) EXPECTED=671ebc1800b30882a150d9fb3be24fdf726cbac70159889057369c7cf3559821"
echo "NF_count=$(grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c)"
echo "cdp_sha_after_build=$(sha256sum cdp_test3.mjs) EXPECTED=6fb27c14aaeff2223ad8b71beeb30734bb4fe14100b79900c740b014dff7d0ba"
node --check cdp_test3.mjs; echo "cdp_check=$?"
echo "--- unit ---"
node test3.mjs > /tmp/p1642/unit147b.log 2>&1; echo "unit_exit=$?"
tail -2 /tmp/p1642/unit147b.log
grep -E "passed, .* failed" /tmp/p1642/unit147b.log | tail -1
cd ~/nf-producer-ee1642-doorfix
echo "wt_status_lines=$(git status --porcelain | wc -l)"
echo "snapshot_paths_in_status=$(git status --porcelain | grep -c 'assets/[0-9]')"
git status --porcelain | head -8
echo "=== BUILD DONE ==="
