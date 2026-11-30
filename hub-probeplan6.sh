#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
grep -n 'teleportTo(' cdp_test3.mjs | head -3
grep -n 'banter' game3.js | grep -i 'NOVA_FOX3\|window\.' | head -3
grep -n 'banterState\|banterSnapshot\|lastBanter' game3.js cdp_test3.mjs | head -5
grep -n 'speedrun:' game3.js | head -2
grep -n 'NOVA_FOX3 = \|NOVA_FOX3={' game3.js | head -2
grep -n 'ideaToggle\|doorPos\|doorAimed' game3.js | head -4
