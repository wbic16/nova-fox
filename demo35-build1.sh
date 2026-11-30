#!/bin/bash
set -e
A=/home/wbic16/nf-env/areas/demo35/engine/integration
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "current EE: $EE"
sed -i "s/NF_SHIP_EE:[0-9]*/NF_SHIP_EE:$EE/" $A/game3.js
grep -o 'NF_SHIP_EE:[0-9]*' $A/game3.js | head -1
cp /home/wbic16/probe-1037.mjs $A/probe-1037.mjs
cd $A
python3 build3.py --lite 2>&1 | tail -15
echo "--- sizes ---"
stat -c '%n %s' index.html lite.html
sha256sum index.html lite.html
ls assets/
