#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== game3.js 5400,5470 demo77 (daily feat/prize trigger) ==="; sed -n '5400,5470p' builds/demo77/game3.js
echo "=== world.js checkDaily 3770,3830 ==="; sed -n '3770,3830p' builds/demo77/world.js
echo "=== where is this game3 block called from? search caller name ==="; sed -n '5380,5402p' builds/demo77/game3.js
echo "=== EE1333 prior diagnosis (hub-diag files in restructure root) ==="; grep -l "1333" ~/workspace/nova-fox-restructure/hidden_files/hub-diag-ee1333*.out 2>/dev/null; cat ~/workspace/nova-fox-restructure/hidden_files/hub-diag-ee1333.out 2>/dev/null | head -60
