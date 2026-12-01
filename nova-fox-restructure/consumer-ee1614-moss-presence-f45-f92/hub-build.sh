#!/bin/bash
set +e
echo "=== CONSUMER EE1614 BUILD demo131 START (MOSS+PRES+F45; HUM REBASE-NEEDED skipped) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1614/builds/demo131 || exit 1
echo "--- verify HUM absent / others present ---"
grep -c "HUM_EPISODE_NOTE_CAP" world.js test3.mjs game3.js
grep -c "mossRises" world.js | head -1
grep -c "meltWouldFlow" world.js | head -1
grep -c "accountSummary" game3.js identity.js | head -2
python3 build3.py > /tmp/c1614-build.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/c1614-build.log
echo "--- narration line(s) ---"
grep -i "narration\|beats" /tmp/c1614-build.log | head -5
for f in game3.js world.js identity.js test3.mjs; do node --check $f 2>&1 && echo "check $f OK"; done
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
sha256sum index.html lite.html
echo "--- unit pre-check on landed tree ---"
node test3.mjs > /tmp/unit-ee1614-pre.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1614-pre.log | tail -5
grep -nE "FAIL|not ok" /tmp/unit-ee1614-pre.log | head -20; echo "fail_grep_done"
cd ~/nf-consumer-ee1614 && echo "status_count=$(git status --porcelain | wc -l)"; git status --porcelain | head -10
echo "=== BUILD DONE ==="
