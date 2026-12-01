#!/bin/bash
set +e
echo "=== CONSUMER EE1628 BUILD demo141 START (F93+F94+F96+F97+MOD landed; F52 REBASE-NEEDED skipped) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1628/builds/demo141 || exit 1
python3 build3.py > /tmp/c1628-build.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/c1628-build.log
grep -i "narration\|beats" /tmp/c1628-build.log | head -5
for f in game3.js world.js test3.mjs music.js; do node --check $f 2>&1 && echo "check $f OK"; done
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
sha256sum index.html lite.html
echo "--- unit pre-check on landed tree (expect 2279/0 = 2279 stack + 0 MOD net; F52 NOT landed) ---"
node test3.mjs > /tmp/unit-ee1628-pre.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1628-pre.log | tail -5
grep -nE "FAIL|not ok" /tmp/unit-ee1628-pre.log | head -20; echo "fail_grep_done"
cd ~/nf-consumer-ee1628 && echo "status_count=$(git status --porcelain | wc -l)"; git status --porcelain | head -5
echo "=== BUILD DONE ==="
