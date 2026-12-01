#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== BINDING_ACTIONS + BIND ==="; sed -n '1155,1240p' $D/game3.js
echo "=== hurt fn ==="; sed -n '3912,3926p' $D/game3.js
echo "=== weapon damage ==="; grep -n "damage:" $D/economy.js $D/game3.js | head -6
echo "=== key dispatch for actions ==="; grep -n "BIND\.\|BIND\[" $D/game3.js | head -20
