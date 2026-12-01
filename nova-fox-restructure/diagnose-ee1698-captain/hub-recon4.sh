#!/bin/bash
set +e
cd ~/nf-consumer-ee1693/builds/demo160 || exit 1
echo "--- harness strike-hint section 1095-1180 ---"
sed -n '1095,1180p' cdp_test3.mjs
echo "--- encounterState def in game3.js ---"
grep -n "encounterState" game3.js | head
grep -n "guardianEncounter" game3.js | head -5
echo "--- NOVA_FOX3 export keys ---"
grep -n "window.NOVA_FOX3\|NOVA_FOX3 =" game3.js | head
echo "--- guardian object fields (boss state etc.) ---"
grep -n "boss:" game3.js | head -5
grep -n "\.boss\.state\|boss\.state" game3.js | head -5
grep -n "kind === \"guardian\"\|kind: \"guardian\"\|'guardian'" world.js game3.js | head -10
echo "=== RECON4 DONE ==="
