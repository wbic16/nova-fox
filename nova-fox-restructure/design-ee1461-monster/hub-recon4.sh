#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
echo "=== spawnMonster 2303-2420 ==="; sed -n '2303,2420p' world.js
echo "=== _realmSurfaceCount 2188-2210 ==="; sed -n '2188,2210p' world.js
echo "=== strikeMonster loc ==="; grep -n "strikeMonster" world.js | head
echo "=== monsterVisible carry loc ==="; grep -n "monsterVisible\|carryMonster" world.js | head -20
echo "=== fightTick loc ==="; grep -n "_fightTick" world.js | head
echo "=== rise helpers 3360-3420 ==="; sed -n '3360,3420p' world.js
echo "=== interval damage 538-575 ==="; sed -n '538,575p' world.js
echo "=== turn cap constants 360-445 ==="; sed -n '360,445p' world.js
echo "=== tables 505-540 ==="; sed -n '505,540p' world.js
