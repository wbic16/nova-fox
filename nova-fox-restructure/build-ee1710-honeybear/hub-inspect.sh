#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
sha256sum "$D"/index.html "$D"/game3.js "$D"/world.js "$D"/test3.mjs "$D"/build3.py "$D"/page3.html "$D"/_built_module3.mjs "$D"/lite.html
grep -o "NF_SHIP_EE:[0-9]*" "$D"/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" "$D"/game3.js | sort | uniq -c
cat ~/nf-ship-ee1705/copy-tree.sh
echo "== surface world =="; grep -n "surface\|SURFACE" "$D"/world.js | head -120
echo "== accel =="; grep -n "monsterAccelFor\|MONSTER_ACCEL\|MONSTER_CEILING\|_monsterMove\|decel\|DECEL" "$D"/world.js | head -80
