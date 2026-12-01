#!/bin/bash
set +e
echo "=== SHIP EE1356 STAMP START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- install.sh search ---"
find ~/nf-repo -path "*fox-launch/install.sh" | head -3
cat ~/nf-repo/engine/backend/fox-launch/install.sh 2>/dev/null || find ~ -maxdepth 4 -name install.sh -path "*fox*" 2>/dev/null | head
# awsbox install check via hub ssh later in stage script
echo "--- worktree setup ---"
if [ -d ~/nf-ship-ee1356 ]; then git -C ~/nf-repo worktree remove --force ~/nf-ship-ee1356 2>&1; fi
git -C ~/nf-repo worktree add -b consumer-ee1356 ~/nf-ship-ee1356 f8edfcdb26f454953335c2c23695323317648f8f 2>&1; echo "wt_exit=$?"
cd ~/nf-ship-ee1356 || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
SHIP_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "SHIP_EE=$SHIP_EE"
echo "$SHIP_EE" > /tmp/ship1356-ee.txt
cd builds/demo73 || exit 1
echo "before tokens:"; grep -rn "NF_SHIP_EE" game3.js page3.html | head -5; grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
sed -i "s/NF_SHIP_EE:1333/NF_SHIP_EE:$SHIP_EE/g; s/Nova Fox (EE1333)/Nova Fox (EE$SHIP_EE)/g" game3.js page3.html
echo "after tokens:"; grep -rn "NF_SHIP_EE" game3.js page3.html | head -5
echo "=== BUILD --lite ==="
python3 build3.py --lite 2>&1 | tail -25; echo "build_exit=${PIPESTATUS[0]}"
ls -la index.html lite.html; sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
echo "title_full:"; grep -o "<title>[^<]*</title>" index.html | head -2
echo "assets_count=$(find assets/$SHIP_EE -type f 2>/dev/null | wc -l)"
ls assets/ | head -20
echo "=== UNIT stamped ==="
node test3.mjs > /tmp/unit-stamped-1356.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-stamped-1356.log | tail -3
cd ~/nf-ship-ee1356 && git status --porcelain | head -80; echo "status_count=$(git status --porcelain | wc -l)"
echo "=== STAMP DONE (no commit yet) ==="
