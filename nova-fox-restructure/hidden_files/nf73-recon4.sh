#!/bin/bash
set +e
cd ~/nf-ship73-stamp/builds/demo73 || exit 1
echo "=== REALMS world ==="; sed -n '86,100p' world.js
echo "=== portalState/teleport ==="; sed -n '11840,12010p' game3.js
echo "=== battleStep ==="; sed -n '5415,5460p' game3.js
echo "=== narration debug ==="; sed -n '1565,1600p' game3.js
echo "=== openRift/closeRift heads ==="; sed -n '6348,6380p' game3.js; sed -n '6461,6520p' game3.js
echo "=== palettes hook ==="; grep -n "palettes:\|paletteNow:\|homePalette:\|realmCoord:" game3.js
sed -n '11700,11840p' game3.js | grep -n "palette\|coord" 
