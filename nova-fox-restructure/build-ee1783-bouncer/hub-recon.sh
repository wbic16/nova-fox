#!/bin/bash
set -u
cd ~/nf-repo || exit 1
W=/tmp/nf176w; mkdir -p $W
git show 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c:builds/demo176/world.js > $W/world.js
git show 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c:builds/demo176/game3.js > $W/game3.js
git show 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c:builds/demo176/test3.mjs > $W/test3.mjs
cd $W
sec(){ echo; echo "##### $1 #####"; }
sec "world fight tables 700-800"; sed -n '700,800p' world.js
sec "world MONSTER_ACCEL + monsterAccelFor 490,570"; sed -n '490,570p' world.js
sec "world REALM_SURFACE_CAP 600,615"; sed -n '600,615p' world.js
sec "world monsterMaxHp 838,860"; sed -n '838,860p' world.js
sec "world _createScroll seeding 2000,2075"; sed -n '2000,2075p' world.js
sec "world _realmSurfaceCount 3105,3135"; sed -n '3105,3135p' world.js
sec "world spawnMonster 3220,3315"; sed -n '3220,3315p' world.js
sec "world monsterVisible 3320,3350"; sed -n '3320,3350p' world.js
sec "world strikeMonster death 3395,3430"; sed -n '3395,3430p' world.js
sec "world Rises helpers grep"; grep -n "Rises(scroll\|Rises =\|function .*Rises\|Rises(" world.js | head -40
