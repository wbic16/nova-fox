#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== economy.js demo77 lines 1,60 ==="; sed -n '1,60p' builds/demo77/economy.js
echo "=== economy.js accrue+convert 260,390 ==="; sed -n '260,390p' builds/demo77/economy.js
echo "=== economy.js identical demo73 vs demo77? ==="; diff -q builds/demo73/economy.js builds/demo77/economy.js; diff builds/demo73/economy.js builds/demo77/economy.js | head -20
echo "=== world.js diff demo73->demo77 full ==="; diff -u builds/demo73/world.js builds/demo77/world.js > /tmp/nf1385/world-diff.txt; wc -l /tmp/nf1385/world-diff.txt; cat /tmp/nf1385/world-diff.txt
