#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### WORLD: role chain head+fallback 3268-3300"
sed -n '3268,3300p' world.js
echo "##### WORLD: list contexts"
sed -n '2448,2462p' world.js
sed -n '2463,2475p' world.js
sed -n '2498,2512p' world.js
sed -n '2716,2730p' world.js
sed -n '3174,3186p' world.js
echo "##### WORLD: carryMonster"
sed -n '3305,3325p' world.js
echo "##### WORLD: spit range ternary"
grep -n "const range = m.kind" world.js
echo "##### WORLD: monsterVisible"
grep -n "monsterVisible" world.js | head -3
echo "##### WORLD: bouncer measures block end / what follows"
sed -n '4920,4945p' world.js
echo "##### WORLD: count plain m.kind bouncer list occurrences"
grep -c 'm.kind === "bouncer"' world.js
grep -n 'm.kind === "bouncer" ?' world.js | wc -l
