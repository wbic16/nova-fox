#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
sed -n '335,375p' world.js
sed -n '440,500p' game3.js
grep -n 'pan\|StereoPanner\|createStereo' game3.js | head -30
sed -n '5980,6030p' game3.js
grep -n 'test.*longears\|== THE LONG-EARS' test3.mjs
sed -n "$(grep -n 'THE LONG-EARS' test3.mjs | head -1 | cut -d: -f1),+15p" test3.mjs
grep -n 'worldSrc\|gameSrc' test3.mjs | head -10
sed -n '1,40p' test3.mjs
