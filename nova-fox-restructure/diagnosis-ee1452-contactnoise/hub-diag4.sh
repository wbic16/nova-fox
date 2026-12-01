#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== teleportTo body demo90 13110-13145 ==="; sed -n '13110,13145p' builds/demo90/game3.js
echo "=== fall hurt context 5600-5625 ==="; sed -n '5600,5625p' builds/demo90/game3.js
echo "=== _fightTick world 2481-2535 ==="; sed -n '2481,2535p' builds/demo90/world.js
echo "=== fight tick cadence ==="; grep -n "FIGHT_ACTION_BASE_TICKS\|fightClock\|_fightTick(m" builds/demo90/world.js | head; sed -n '1900,1915p' builds/demo90/world.js
echo "=== engagement condition surface ==="; sed -n '1740,1755p' builds/demo90/world.js; sed -n '1775,1790p' builds/demo90/world.js
echo "=== harness yaw sets between line 900 and 1002 ==="; sed -n '900,1002p' builds/demo90/cdp_test3.mjs | grep -n "yaw\|teleport\|walkThrough\|cross" 
echo "=== DONE ==="
