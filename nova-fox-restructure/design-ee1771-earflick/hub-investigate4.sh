#!/bin/bash
set -u
WT=~/nf-ship-ee1768; G=$WT/builds/demo174/game3.js; W=$WT/builds/demo174/world.js; T=$WT/builds/demo174/test3.mjs
echo "=== sfx object 205-720 ==="; sed -n '205,720p' $G | nl -ba -v205
echo "=== world prince helpers 4820,4850 ==="; sed -n '4820,4850p' $W | nl -ba -v4820
echo "=== all sfx. call sites ==="; grep -n "sfx\." $G
echo "=== strike/spit definitions anywhere ==="; grep -n "strike\|spit" $G | head -n 300
