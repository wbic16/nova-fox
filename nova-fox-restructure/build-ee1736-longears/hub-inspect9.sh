#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== monsterMeshYaw / monsterWorldPos ==="; grep -n "function monsterMeshYaw\|function monsterWorldPos" game3.js world.js
sed -n "$(grep -n 'function monsterWorldPos' game3.js | cut -d: -f1),+8p" game3.js
grep -n "monsterMeshYaw" world.js | head -3
sed -n "$(grep -n 'export function monsterMeshYaw' world.js | cut -d: -f1),+6p" world.js
echo "=== mesh rotation set in sync ==="; sed -n '6300,6380p' game3.js
echo "=== game3 import from world ==="; awk '/^import \{/,/from "\.\/world\.js"/' game3.js | head -40
grep -n "HONEYBEAR_HUM_GAIN" game3.js | head -3
