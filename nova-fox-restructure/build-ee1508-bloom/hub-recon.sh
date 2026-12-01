#!/bin/bash
set +e
cd ~/nf-repo/builds/demo96 || exit 9
echo "===TABLES 380-570==="
sed -n '380,570p' world.js
echo "===RISE CHAIN 1330,1380==="
sed -n '1330,1380p' world.js
echo "===HUNT LISTS grep==="
grep -n 'm.kind === "surface"' world.js | head -60
echo "===COUNT 2195,2220==="
sed -n '2195,2220p' world.js
echo "===SPAWN 2345,2430==="
sed -n '2345,2430p' world.js
echo "===VISIBLE 2400,2460==="
sed -n '2400,2460p' world.js
echo "===STRIKE SCAR 2470,2560==="
sed -n '2470,2560p' world.js
echo "===FIGHTTICK range==="
grep -n "const range" world.js
echo "===RISE HELPERS 3370,3460==="
sed -n '3370,3460p' world.js
echo "===GAME3 withe grep==="
grep -n "withe" game3.js
echo "===GAME3 mesh withe context==="
grep -n 'kind === "withe"' game3.js
echo "===GAME3 INTROS==="
sed -n '4800,4870p' game3.js
echo "===GAME3 hurt/morph grep==="
grep -n "monsterHurt\|monsterMorph\|128\|520" game3.js | head -40
echo "===GAME3 carry lists==="
grep -n 'm.kind !== "surface"' game3.js
echo "===TEST import 1,40==="
sed -n '1,40p' test3.mjs
echo "===TEST withe anchor tail==="
grep -n "THE WITHE\|THE THICKET\|thicket: its mesh" test3.mjs
echo "===orchid realm==="
grep -n "orchid" world.js | head -40
grep -n "orchid" game3.js | head -20
