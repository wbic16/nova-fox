#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== menu rows in page3.html ==="; grep -n "menu-" $D/page3.html | head -20
echo "=== panelControls menu ==="; grep -n "panelControls" $D/game3.js | head -5; sed -n '7670,7700p' $D/game3.js
echo "=== LAN block full ==="; sed -n '7785,7830p' $D/game3.js
echo "=== menu wiring ==="; sed -n '7939,7990p' $D/game3.js
