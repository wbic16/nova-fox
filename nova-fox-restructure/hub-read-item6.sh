#!/bin/bash
D=~/nf-ship66/builds/demo66
echo "=== world.js size ==="; wc -l $D/world.js $D/game3.js $D/test3.mjs
echo "=== world monster grep ==="; grep -n "monster\|Monster\|spawnMonster\|REALM_SURFACE_CAP\|PACK_SHARE\|carryMonster\|_createScroll\|snare\|SCAR\|husk\|glimmer\|surface\|guardian\|wisp" $D/world.js | head -n 250
echo "=== game3 monster grep ==="; grep -n "buildMonsterMesh\|MONSTER_INTROS\|introKindKey\|monster" $D/game3.js | head -n 120
