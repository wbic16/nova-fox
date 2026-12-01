#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### WORLD: rise chain"
grep -n "bouncerRises\|flickerRises" world.js | head
sed -n '2035,2075p' world.js
echo "##### WORLD: role chain"
grep -n '"hunter"\|"stalker"' world.js | head -30
echo "##### WORLD: hp chains"
grep -n 'kind === "bouncer" ? 2' world.js
grep -n "monsterMaxHp" world.js | head
