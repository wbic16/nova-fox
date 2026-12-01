#!/bin/bash
set +e
cd ~/nf-repo/builds/demo93 || exit 9
echo "=== hunt tick 1860-1895 ==="; sed -n '1860,1895p' world.js
echo "=== brace glance ==="; grep -n "braces\|rearArc\|guardTicks" world.js | head -20; sed -n '2420,2455p' world.js
echo "=== game3 hurt/morph ==="; sed -n '320,380p' game3.js
echo "=== game3 mesh ==="; grep -n "buildMonsterMesh\|undercut.*score\|MONSTER_INTROS\|introKindKey" game3.js | head -20
sed -n '4616,4780p' game3.js
echo "=== game3 rift lists ==="; grep -n 'm.kind !== "surface"' game3.js
echo "=== game3 eye ==="; grep -n "0xd8e2c8\|kind === \"undercut\" ? 1.6" game3.js | head
echo "=== test imports ==="; sed -n '1,40p' test3.mjs
echo "=== stratum test section ==="; grep -n "THE STRATUM\|== THE UNDERCUT" test3.mjs | head
