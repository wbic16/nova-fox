#!/bin/bash
D=~/nf-ship66/builds/demo66
echo "=== game3 snare apply 4430-4500 ==="; sed -n '4430,4500p' $D/game3.js
echo "=== game3 sync fade 3315-3435 ==="; sed -n '3315,3435p' $D/game3.js
echo "=== carryMonster callers ==="; grep -n "carryMonster" $D/game3.js $D/world.js $D/test3.mjs
echo "=== _noteSeen callers ==="; grep -n "_noteSeen\|_realmSurfaceCount" $D/world.js $D/test3.mjs $D/game3.js
echo "=== game3 monster kind filters ==="; grep -n 'kind === "surface"\|kind !== "surface"\|"surface"' $D/game3.js | head -n 60
