#!/bin/bash
set +e
echo "=== CONSUMER EE1600 BUILD demo126 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1600/builds/demo126 || exit 1
python3 build3.py > /tmp/c1600-build.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/c1600-build.log
echo "--- narration line(s) ---"
grep -i "narration\|beats" /tmp/c1600-build.log | head -5
for f in game3.js world.js economy.js test3.mjs; do node --check $f 2>&1 && echo "check $f OK"; done
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
sha256sum index.html lite.html
echo "--- unit pre-check on landed tree ---"
node test3.mjs > /tmp/unit-ee1600-pre.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1600-pre.log | tail -5
grep -nE "FAIL|not ok" /tmp/unit-ee1600-pre.log | head -20; echo "fail_grep_done"
cd ~/nf-consumer-ee1600 && echo "status_count=$(git status --porcelain | wc -l)"; git status --porcelain | head -10
echo "=== BUILD DONE ==="
