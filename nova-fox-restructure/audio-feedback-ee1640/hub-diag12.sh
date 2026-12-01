#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
grep -n 'function hurtPlayer' game3.js
sed -n "$(grep -n 'function hurtPlayer' game3.js | cut -d: -f1),+12p" game3.js
grep -n 'mpHurt(dmg' game3.js | head -2
sed -n "$(grep -n 'mpHurt(dmg' game3.js | head -1 | cut -d: -f1),+4p" game3.js
grep -n 'invuln' game3.js | head -8
