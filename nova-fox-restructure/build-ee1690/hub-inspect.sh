#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
echo "== demo158 in ship worktree =="
ls "$D" | head -60
sha256sum "$D"/index.html "$D"/game3.js "$D"/world.js "$D"/test3.mjs "$D"/build3.py "$D"/page3.html "$D"/_built_module3.mjs "$D"/lite.html 2>&1
grep -o "NF_SHIP_EE:[0-9]*" "$D"/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" "$D"/game3.js | sort | uniq -c
cat ~/nf-ship-ee1685/copy-tree.sh
echo "== whistler constants world.js =="
grep -n -i "whistler\|WHISTLER" "$D"/world.js | head -80
echo "== whistler game3 =="
grep -n -i "whistler\|WHISTLER" "$D"/game3.js | head -120
echo "== whistler test =="
grep -n -i "whistler" "$D"/test3.mjs | head -80
echo "== guardian world =="
grep -n -i "guardian\|GUARDIAN" "$D"/world.js | head -120
echo "== guardian game3 lines =="
grep -n -i "guardian\|syncMonster\|buildMonsterMesh" "$D"/game3.js | head -160
