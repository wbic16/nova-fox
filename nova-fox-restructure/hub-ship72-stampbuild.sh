#!/bin/bash
set +e
cd ~/nf-gfix || exit 1
echo "branch=$(git branch --show-current) HEAD=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo:"; git ls-remote origin exo
echo "origin_exo=$(git rev-parse origin/exo)"
if [ "$(git rev-parse HEAD)" != "997ab038ccbbbabc3cbd422613dffa1fd2f1f75d" ]; then echo "STOP_HEAD_MISMATCH"; exit 2; fi
if [ "$(git rev-parse origin/exo)" != "997ab038ccbbbabc3cbd422613dffa1fd2f1f75d" ]; then echo "STOP_EXO_MOVED"; exit 3; fi
SHIP_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "SHIP_EE=$SHIP_EE now=$(date -Is) unix=$(date +%s)"
echo "$SHIP_EE" > /tmp/ship72-ship-ee.txt
cd builds/demo72 || exit 1
echo "=== NF_SHIP_EE source locations (pre) ==="
grep -rn "NF_SHIP_EE" game3.js page3.html | head -10
grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
sed -i "s/NF_SHIP_EE:1315/NF_SHIP_EE:$SHIP_EE/g; s/Nova Fox (EE1315)/Nova Fox (EE$SHIP_EE)/g" game3.js page3.html
echo "=== post ==="
grep -rn "NF_SHIP_EE" game3.js page3.html | head -10
grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
echo "count_1315_left_game_page=$(grep -c 'NF_SHIP_EE:1315' game3.js page3.html | paste -sd, -)"
echo "=== BUILD ==="
python3 build3.py --lite 2>&1 | tail -20; echo "build_exit=${PIPESTATUS[0]}"
echo "=== ARTIFACT CHECKS ==="
ls -la index.html lite.html; sha256sum index.html lite.html
echo "index_size=$(stat -c %s index.html) lite_size=$(stat -c %s lite.html)"
echo "index_NF_SHIP_EE:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF_SHIP_EE:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
echo "index_1315_count=$(grep -o 'NF_SHIP_EE:1315' index.html | wc -l) lite_1315_count=$(grep -o 'NF_SHIP_EE:1315' lite.html | wc -l)"
echo "title_full:"; grep -o "<title>[^<]*</title>" index.html | head -2
echo "title_lite:"; grep -o "<title>[^<]*</title>" lite.html | head -2
ls assets/ | tail -8
echo "assets_ship_count=$(ls assets/$SHIP_EE 2>/dev/null | wc -l)"
echo "assets_1315_count=$(ls assets/1315 2>/dev/null | wc -l) assets_1315_exists=$(test -d assets/1315 && echo yes || echo no)"
ls assets/$SHIP_EE 2>/dev/null
echo "cover_sha=$(sha256sum ../demo72/cover.jpg 2>/dev/null; sha256sum cover.jpg 2>/dev/null; ls -la cover.jpg assets/cover.jpg 2>/dev/null)"
ls -la . | head -30
echo "=== UNIT ==="
node test3.mjs > /tmp/ship72-unit.txt 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/ship72-unit.txt | tail -5
tail -5 /tmp/ship72-unit.txt
echo "=== GIT STATUS ==="
cd ~/nf-gfix && git status --porcelain | head -80
echo "git_status_count=$(git status --porcelain | wc -l)"
echo "=== DONE STAMPBUILD SHIP72 ==="
