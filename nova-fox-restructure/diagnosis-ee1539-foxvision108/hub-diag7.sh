#!/bin/bash
set +e
cd ~/nf-repo/builds/demo100 || exit 1
echo "=== world 340-390 FAMILIAR_RANGE ==="; sed -n '340,390p' world.js
echo "=== world 600-700 foxVisionToggle/Reveals ==="; sed -n '600,700p' world.js
echo "=== spawnMonster def ==="; grep -n "spawnMonster" world.js game3.js; sed -n '2320,2428p' world.js
echo "=== tick phase advance / monster loop 1566-1600 + 1680-1830 ==="; sed -n '1566,1610p' world.js; echo ---; sed -n '1680,1835p' world.js
echo "=== game3 visionReveals/familiarSeen 6920-6960 ==="; sed -n '6920,6965p' game3.js
echo "=== game3 familiarSeen handle 13225-13250 ==="; sed -n '13225,13255p' game3.js
echo "=== game3 subspace interval 12040-12070 ==="; sed -n '12040,12070p' game3.js
echo "=== spawnMonster usages for surface in tests ==="; grep -n "spawnMonster" test3.mjs cdp_test3.mjs | head -60
echo "=== DONE ==="
