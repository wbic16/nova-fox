#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== cdp_test3 size + chrome launch ==="; wc -l $D/cdp_test3.mjs; grep -n "remote-debugging\|user-data-dir\|spawn(" $D/cdp_test3.mjs | head -8
echo "=== walk helpers ==="; grep -n "walkUntil\|dispatchKeyEvent\|keyDown\|forwardKey\|scheme" $D/cdp_test3.mjs | head -25
echo "=== teleport hooks in game ==="; grep -n "teleport\|setPos\|placeFox" $D/game3.js | head -8
echo "=== eval helper ==="; grep -n "function evalJs\|evalJs =" $D/cdp_test3.mjs | head -4
