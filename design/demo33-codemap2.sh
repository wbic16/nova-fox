#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== world.js: pocket/genesis/terrain =="
grep -n 'transitPocket\|REALM_TERRAIN\|baseBlockAt\|genesis\|function generate\|vault' $A/world.js | head -40
echo "== game3.js: save/inscription anchors =="
grep -n 'inscription\|saveWorld\|loadWorld\|localStorage\|persist\|carve\|chisel' $A/game3.js | head -50
echo "== game3.js: openRift/closeRift/showRiftEnd =="
grep -n 'function openRift\|function closeRift\|function showRiftEnd\|riftLink =\|openRift(' $A/game3.js | head -20
echo "== economy.js anchors =="
grep -n 'flux\|credit\|balance\|purse\|coin\|export' $A/economy.js | head -50
