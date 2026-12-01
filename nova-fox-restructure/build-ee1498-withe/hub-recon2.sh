#!/bin/bash
set +e
cd ~/nf-repo/builds/demo95 || exit 9
echo "=== L1735-1800 ==="; sed -n '1735,1800p' world.js
echo "=== L1870-1895 ==="; sed -n '1870,1895p' world.js
echo "=== L1960-1985 ==="; sed -n '1960,1985p' world.js
echo "=== L2250-2270 ==="; sed -n '2250,2270p' world.js
echo "=== kind !== lists ==="; grep -n 'kind !==' world.js | head -20
echo "=== snare in world ==="; grep -n "snare" world.js | head -30
echo "=== game3 hurt/morph ==="; grep -n "monsterHurt\|monsterMorph\|kind === \"thicket\"\|kind === \"stratum\"" game3.js | head -40
echo "=== game3 intros ==="; grep -n "MONSTER_INTROS\|introKindKey" game3.js | head
echo "=== game3 carry lists ==="; grep -n 'kind !== "stratum"' game3.js | head
echo "=== game3 mesh thicket ==="; grep -n "thicket" game3.js | head -40
echo "=== test3 imports ==="; sed -n '1,40p' test3.mjs
echo "=== test3 stratum section location ==="; grep -n "THE STRATUM ==\|THE THICKET ==\|stratum:" test3.mjs | head -20
