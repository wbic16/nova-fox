#!/bin/bash
set +e
echo "=== SHIP73 STAMP START ==="
echo "now=$(date -Is) unix=$(date +%s)"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1; echo "fetch_exit=$?"
EXO=$(git rev-parse origin/exo); echo "origin_exo=$EXO"
if [ "$EXO" != "bb9ee4902dcff0df5c4adbfb0254201eaca6bf75" ]; then echo "STOP_EXO_NOT_BB9EE49"; exit 3; fi
if [ -d ~/nf-ship73-stamp ]; then git worktree remove --force ~/nf-ship73-stamp 2>&1; git branch -D consumer-demo73 2>/dev/null; fi
git worktree add -b consumer-demo73 ~/nf-ship73-stamp bb9ee4902dcff0df5c4adbfb0254201eaca6bf75 2>&1; echo "worktree_exit=$?"
cd ~/nf-ship73-stamp || exit 1
echo "stamp_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
SHIP_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "SHIP_EE=$SHIP_EE now=$(date -Is) unix=$(date +%s)"
echo "$SHIP_EE" > /tmp/ship73-ship-ee.txt
cd builds/demo73 || exit 1
echo "=== NF_SHIP_EE source locations (pre) ==="
grep -rn "NF_SHIP_EE" game3.js page3.html | head -10
grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
sed -i "s/NF_SHIP_EE:1319/NF_SHIP_EE:$SHIP_EE/g; s/Nova Fox (EE1319)/Nova Fox (EE$SHIP_EE)/g" game3.js page3.html
echo "=== post ==="
grep -rn "NF_SHIP_EE" game3.js page3.html | head -10
grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
echo "=== BUILD (python3 build3.py, full) ==="
python3 build3.py 2>&1 | tail -25; echo "build_exit=${PIPESTATUS[0]}"
echo "=== ARTIFACT CHECKS ==="
ls -la index.html lite.html; sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
echo "index_1319_count=$(grep -o 'NF_SHIP_EE:1319' index.html | wc -l) lite_1319_count=$(grep -o 'NF_SHIP_EE:1319' lite.html | wc -l)"
echo "title_full:"; grep -o "<title>[^<]*</title>" index.html | head -2
echo "title_lite:"; grep -o "<title>[^<]*</title>" lite.html | head -2
echo "assets_ship_count=$(find assets/$SHIP_EE -type f 2>/dev/null | wc -l)"
echo "assets_ship_music_count=$(find assets/$SHIP_EE/music -type f 2>/dev/null | wc -l)"
ls assets/$SHIP_EE 2>/dev/null | head; ls assets/$SHIP_EE/music 2>/dev/null | head -15
sha256sum assets/cover.jpg; stat -c "%s %n" assets/cover.jpg
echo "=== UNIT (stamped tree) ==="
node test3.mjs > /tmp/ship73-unit-stamped.txt 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/ship73-unit-stamped.txt | tail -3
if ! grep -q "1151 passed, 0 failed" /tmp/ship73-unit-stamped.txt; then echo "STOP_UNIT_NOT_1151"; tail -20 /tmp/ship73-unit-stamped.txt; exit 10; fi
echo "UNIT_OK_1151_STAMPED"
echo "=== GIT STATUS ==="
cd ~/nf-ship73-stamp && git status --porcelain | head -80
echo "git_status_count=$(git status --porcelain | wc -l)"
echo "=== DONE STAMPBUILD (no commit yet) ==="
