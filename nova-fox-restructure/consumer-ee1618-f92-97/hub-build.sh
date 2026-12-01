#!/bin/bash
set +e
echo "=== CONSUMER EE1618 BUILD demo135 START (F92+F95 landed; F93 F94 F96 F97 REBASE-NEEDED skipped) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1618/builds/demo135 || exit 1
python3 build3.py > /tmp/c1618-build.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/c1618-build.log
grep -i "narration\|beats" /tmp/c1618-build.log | head -5
for f in game3.js world.js test3.mjs; do node --check $f 2>&1 && echo "check $f OK"; done
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
sha256sum index.html lite.html
echo "--- unit pre-check on landed tree (expect 2205/0 = 2177+17 F92 +11 F95) ---"
node test3.mjs > /tmp/unit-ee1618-pre.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1618-pre.log | tail -5
grep -nE "FAIL|not ok" /tmp/unit-ee1618-pre.log | head -20; echo "fail_grep_done"
cd ~/nf-consumer-ee1618 && echo "status_count=$(git status --porcelain | wc -l)"; git status --porcelain | head -5
echo "=== BUILD DONE ==="
