#!/bin/bash
set +e
echo "=== CONSUMER EE1427 STAMP START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
if [ -d ~/nf-ship-ee1427 ]; then git -C ~/nf-repo worktree remove --force ~/nf-ship-ee1427 2>&1; git -C ~/nf-repo branch -D consumer-ee1427 2>&1; fi
git -C ~/nf-repo worktree add -b consumer-ee1427 ~/nf-ship-ee1427 2089be077a71bffba59e3764180f9eddbf68b1ea 2>&1; echo "wt_exit=$?"
cd ~/nf-ship-ee1427 || exit 1
echo "head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
SHIP_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "SHIP_EE=$SHIP_EE"; echo "$SHIP_EE" > /tmp/ship1427-ee.txt
cd builds/demo82 || exit 1
echo "before:"; grep -rn "NF_SHIP_EE" game3.js page3.html | head -5; grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
sed -i "s/NF_SHIP_EE:1414/NF_SHIP_EE:$SHIP_EE/g; s/Nova Fox (EE1414)/Nova Fox (EE$SHIP_EE)/g" game3.js page3.html
echo "after:"; grep -rn "NF_SHIP_EE" game3.js page3.html | head -5; grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
python3 build3.py --lite 2>&1 | tail -15; echo "build_exit=${PIPESTATUS[0]}"
ls -la index.html lite.html; sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
echo "title_full:"; grep -o "<title>[^<]*</title>" index.html | head -2
echo "title_lite:"; grep -o "<title>[^<]*</title>" lite.html | head -2
echo "assets_count=$(find assets/$SHIP_EE -type f 2>/dev/null | wc -l)"; ls assets/ | head -20
echo "loader_line:"; grep -o '"fullUrl": "[^"]*"' lite.html; grep -o '"packageUrl": "[^"]*"' lite.html; grep -o 'src="assets/cover.jpg"' lite.html | head -1
node test3.mjs > /tmp/unit-stamped-1427.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-stamped-1427.log | tail -3
cd ~/nf-ship-ee1427 && echo "status_count=$(git status --porcelain | wc -l)"; git status --porcelain | grep -v "assets/$SHIP_EE" | head -20
echo "=== STAMP DONE (no commit yet) ==="
