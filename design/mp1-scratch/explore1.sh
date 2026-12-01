#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== sizes ==="; wc -l $D/game3.js $D/build3.py $D/test3.mjs $D/page3.html $D/gdial.js $D/shiplog.js
echo "=== build3 parts list ==="; sed -n '280,330p' $D/build3.py
echo "=== PART_NAMES ==="; sed -n '360,390p' $D/build3.py
echo "=== gdial.js head (module idiom) ==="; head -40 $D/gdial.js
echo "=== token handling in game3 ==="; grep -n "np_token\|npToken\|gameToken\|localStorage" $D/game3.js | head -30
echo "=== gateway base ==="; grep -n "phext.tech\|api/v2\|GATEWAY\|gatewayBase\|API_BASE" $D/game3.js | head -30
