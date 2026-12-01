#!/bin/bash
set +e
echo "=== SHIP73 STAMP2 (--lite) START ==="
cd ~/nf-ship73-stamp || exit 1
echo "head=$(git rev-parse HEAD)"
git checkout -- builds/demo73 2>&1; echo "reset_exit=$?"
rm -rf builds/demo73/assets/1333
git status --porcelain | head; echo "status_count=$(git status --porcelain | wc -l)"
SHIP_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "SHIP_EE=$SHIP_EE now=$(date -Is) unix=$(date +%s)"
echo "$SHIP_EE" > /tmp/ship73-ship-ee.txt
cd builds/demo73 || exit 1
sed -i "s/NF_SHIP_EE:1319/NF_SHIP_EE:$SHIP_EE/g; s/Nova Fox (EE1319)/Nova Fox (EE$SHIP_EE)/g" game3.js page3.html
grep -rn "NF_SHIP_EE" game3.js page3.html | head -5
grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
echo "=== BUILD --lite ==="
python3 build3.py --lite 2>&1 | tail -25; echo "build_exit=${PIPESTATUS[0]}"
echo "=== ARTIFACT CHECKS ==="
ls -la index.html lite.html; sha256sum index.html lite.html
echo "index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "lite_NF:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
echo "index_1319=$(grep -o 'NF_SHIP_EE:1319' index.html | wc -l)"
echo "title_full:"; grep -o "<title>[^<]*</title>" index.html | head -2
echo "title_lite:"; grep -o "<title>[^<]*</title>" lite.html | head -2
echo "assets_ship_find_count=$(find assets/$SHIP_EE -type f | wc -l)"
echo "assets_ship_music_count=$(find assets/$SHIP_EE/music -type f 2>/dev/null | wc -l)"
echo "assets_1319_find_count=$(find assets/1319 -type f | wc -l)"
diff <(cd assets/1319 && find . -type f | sort) <(cd assets/$SHIP_EE && find . -type f | sort) && echo "ASSET_NAME_SET_MATCHES_1319"
sha256sum assets/cover.jpg; stat -c "%s %n" assets/cover.jpg
echo "=== UNIT (stamped tree) ==="
node test3.mjs > /tmp/ship73-unit-stamped.txt 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/ship73-unit-stamped.txt | tail -3
if ! grep -q "1151 passed, 0 failed" /tmp/ship73-unit-stamped.txt; then echo "STOP_UNIT_NOT_1151"; tail -20 /tmp/ship73-unit-stamped.txt; exit 10; fi
echo "UNIT_OK_1151_STAMPED"
cd ~/nf-ship73-stamp && echo "git_status_count=$(git status --porcelain | wc -l)"; git status --porcelain | head -80
echo "=== DONE STAMP2 (no commit yet) ==="
