#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
grep -n 'sunDirFor' game3.js world.js test3.mjs | head -20
sed -n "$(grep -n 'function sunDirFor' game3.js | head -1 | cut -d: -f1),+25p" game3.js
grep -n 'sunDirFor\|SUN_DIR' world.js | head
grep -n -i 'cold' game3.js | head -40
grep -n 'angleWrap' game3.js | head -3
grep -n 'longearsTick\|honeybearHum()' game3.js | head -20
sed -n "$(grep -n 'longearsTick()' game3.js | head -1 | cut -d: -f1),+30p" game3.js
grep -n 'import\|from "./world' game3.js | head -5
grep -n 'LONGEARS_' game3.js | head -5
# how game imports world constants
sed -n '1,60p' game3.js | head -60
grep -n 'eye' game3.js | sed -n '1,20p'
sed -n '5100,5160p' game3.js
