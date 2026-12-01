#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== buildMonsterMesh ==="; sed -n '3027,3120p' $D/game3.js
echo "=== sprite at 3160,3195 ==="; sed -n '3160,3195p' $D/game3.js
echo "=== LAN block ==="; grep -n "const LAN\|LAN = \|openToLan" $D/game3.js | head -6
