#!/bin/bash
set -x
cd ~/nf-build-ee1773/builds/demo175 || exit 9
grep -n '_lastSoundAt' game3.js test3.mjs world.js || echo "no _lastSoundAt in test/world"
echo "--- spit site ---"
sed -n '7635,7660p' game3.js
echo "--- applyStrikeHit ---"
grep -n 'applyStrikeHit\|function tryStrike' game3.js
sed -n '8179,8215p' game3.js
echo "--- tryStrike ---"
sed -n '8315,8355p' game3.js
echo "--- prince test block ---"
grep -n 'prince:' test3.mjs
sed -n '8900,8970p' test3.mjs
echo "--- precedents ---"
sed -n '530,534p' test3.mjs; sed -n '2207,2211p' test3.mjs; sed -n '3435,3439p' test3.mjs
grep -n 'gameSrcP' test3.mjs | head -20
