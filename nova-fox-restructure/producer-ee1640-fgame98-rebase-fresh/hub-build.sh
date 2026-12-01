#!/bin/bash
set +e
echo "=== PRODUCER EE1640 F98-FRESH BUILD+UNIT ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-producer-ee1640-f98fresh || exit 1
echo "--- verify merged game3 union point (F98 splash line + F93 F1 block) ---"
grep -n 'authprompt.*dismissSplash\|dismissSplash.*authprompt' /tmp/p1640/merged-game3.js | head -3
grep -n 'F-GAME-93' /tmp/p1640/merged-game3.js | head -10
echo "merged_game3_F98_splash=$(grep -c 'a key aimed at the sign-in card is the card' /tmp/p1640/merged-game3.js)"
echo "base_game3_F98_splash=$(grep -c 'a key aimed at the sign-in card is the card' /tmp/p1640/base-game3.js)"
echo "other_game3_F98_splash=$(grep -c 'a key aimed at the sign-in card is the card' /tmp/p1640/other-game3.js)"
echo "cur_game3_F98_splash=$(grep -c 'a key aimed at the sign-in card is the card' builds/demo146/game3.js)"
echo "--- verify merged test3 EOF order ---"
grep -n 'F-GAME-52 slice 1\|F-GAME-98: the license-key' /tmp/p1640/merged-test3.mjs
echo "merged_F52_block_count=$(grep -c 'F-GAME-52 slice 1 (EE 1617)' /tmp/p1640/merged-test3.mjs) merged_F98_header_count=$(grep -c 'F-GAME-98: the license-key dialog accepts a key, and sits centered' /tmp/p1640/merged-test3.mjs)"
tail -8 /tmp/p1640/merged-test3.mjs
echo "--- apply merged files ---"
for f in game3.js page3.html test3.mjs; do cp /tmp/p1640/merged-$f builds/demo146/$f; echo "applied $f diff_vs_demo145_lines=$(diff builds/demo145/$f builds/demo146/$f | wc -l) diff_vs_other_demo144_lines=$(diff /tmp/p1640/other-$f builds/demo146/$f | wc -l)"; done
echo "--- syntax ---"
cp builds/demo146/game3.js /tmp/p1640/game3-check.mjs; node --check /tmp/p1640/game3-check.mjs; echo "game3_check=$?"
node --check builds/demo146/test3.mjs; echo "test3_check=$?"
echo "--- build full ---"
cd builds/demo146 || exit 1
python3 build3.py > /tmp/p1640/build-full.log 2>&1; echo "build_full_exit=$?"
tail -5 /tmp/p1640/build-full.log
python3 build3.py --lite > /tmp/p1640/build-lite.log 2>&1; echo "build_lite_exit=$?"
tail -5 /tmp/p1640/build-lite.log
grep -i 'rule 6\|git-guard\|ignored' /tmp/p1640/build-full.log /tmp/p1640/build-lite.log | head -5
echo "index_sha=$(sha256sum index.html)"
echo "NF_count=$(grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c)"
echo "--- unit ---"
node test3.mjs > /tmp/p1640/unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/p1640/unit.log
grep -c 'check(' test3.mjs
cd ~/nf-producer-ee1640-f98fresh
echo "wt_status:"; git status --porcelain | head -10
echo "snapshot_paths_in_status=$(git status --porcelain | grep -c 'assets/[0-9]')"
echo "=== BUILD DONE ==="
