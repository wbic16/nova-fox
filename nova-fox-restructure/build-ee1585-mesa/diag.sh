#!/bin/bash
set +e
cd ~/nf-repo/builds/demo116 || exit 9
echo "=== seed derivation ==="
grep -n "seed" world.js | grep -i "logos\|realm.*seed\|seed.*realm\|_seed\|seed:" | head -20
grep -n "logos-prime" world.js test3.mjs | head -20
grep -n "getScroll" world.js | head -5
sed -n '/getScroll(realmId/,/^  }/p' world.js | head -40
echo "=== stale spit pins in test3.mjs ==="
grep -n 'const range = m.kind' test3.mjs
grep -n "spit-range ternary" test3.mjs
