#!/bin/bash
set +e
cd ~/nf-repo/builds/demo98 || exit 9
echo "=== game3 hurt ==="
sed -n '340,390p' game3.js
echo "=== morph ternaries ==="
grep -n "monsterMorph\|kind === \"bloom\" ? 144\|kind === \"bloom\" ? 580\|kind === \"reach\" ? 152" game3.js | head -n 40
sed -n '370,385p' game3.js
echo "=== eye ternary ==="
sed -n '4655,4685p' game3.js
echo "=== mesh reach/bloom ==="
grep -n 'if (kind === "reach")\|if (kind === "bloom")\|drawn long and low\|broad petal' game3.js
sed -n '4760,4880p' game3.js
echo "=== intros ==="
grep -n "MONSTER_INTROS\|reach: { name\|bloom: { name" game3.js | head
sed -n '4865,4920p' game3.js
echo "=== rift lists ==="
grep -n 'm.kind !== "reach"' game3.js
echo "=== test import ==="
sed -n '1,40p' test3.mjs
echo "=== test reach section head/tail ==="
grep -n "THE REACH\|THE BLOOM" test3.mjs | head
echo "=== halycon realm id ==="
grep -n "halycon" world.js | head -n 60
grep -n "halycon" game3.js | head -n 40
grep -n "REALM.*halycon\|\"halycon\"" test3.mjs | head -n 40
