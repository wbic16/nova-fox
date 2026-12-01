#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== rises 3360-3420 ==="; sed -n '3360,3420p' world.js
echo "=== rise sel 1330-1355 ==="; sed -n '1330,1355p' world.js
echo "=== HP / spawn ==="; grep -n "MONSTER_HP\|monsterHp\|hp.*husk\|husk.*4\|spawnMonster" world.js | head -60
echo "=== REALM_SURFACE / cap ==="; grep -n "REALM_SURFACE_CAP\|_realmSurfaceCount" world.js
echo "=== snare ==="; grep -n "snare" world.js | head -60
echo "=== pack / noteSeen ==="; grep -n "_noteSeen\|pack\|strikeMonster" world.js | head -80
