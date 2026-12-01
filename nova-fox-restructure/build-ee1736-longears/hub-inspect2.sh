#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== honeybear world loc ==="; grep -n "HONEYBEAR\|honeybear" world.js | head -n 80
echo "=== accel/ceil ==="; grep -n "MONSTER_ACCEL\|monsterAccelFor\|MONSTER_CEILING\|_monsterMove\|_monsterEnterable" world.js | head -n 80
echo "=== game honeybear/captain sync ==="; grep -n "syncHoneybear\|syncCaptain\|honeybearHum\|HONEYBEAR\|syncMonsterMeshes\|buildMonsterMesh" game3.js | head -n 80
echo "=== test honeybear ==="; grep -n "honeybear" test3.mjs | head -n 80
echo "=== test imports head ==="; sed -n '1,60p' test3.mjs
