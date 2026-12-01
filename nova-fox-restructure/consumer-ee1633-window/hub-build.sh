#!/bin/bash
set +e
echo "=== CONSUMER EE1633 BUILD demo143 START (F52+SNAP landed; F98 REBASE-NEEDED skipped) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1633/builds/demo143 || exit 1
python3 build3.py > /tmp/c1633-build.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/c1633-build.log
grep -i "narration\|beats\|git-guard" /tmp/c1633-build.log | head -8
for f in game3.js world.js test3.mjs; do node --check $f 2>&1 && echo "check $f OK"; done
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
sha256sum index.html lite.html
echo "assets_dirs:"; ls assets/
echo "--- unit pre-check on landed tree (expect 2296/0 = 2279 demo141 + 17 F52; F98 NOT landed) ---"
node test3.mjs > /tmp/unit-ee1633-pre.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1633-pre.log | tail -5
grep -nE "FAIL|not ok" /tmp/unit-ee1633-pre.log | head -20; echo "fail_grep_done"
cd ~/nf-consumer-ee1633 && echo "status_count=$(git status --porcelain | wc -l)"; echo "status_snapshot_paths=$(git status --porcelain | grep -cE 'assets/[0-9]+/')"
echo "=== BUILD DONE ==="
