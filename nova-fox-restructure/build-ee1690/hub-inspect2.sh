#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
echo "=== world whistler block 4160-4300 ==="; sed -n '4160,4320p' "$D/world.js"
echo "=== world whistle hz ==="; grep -n "WHISTLE_\|whistleNoteHz\|whistleGainAt" "$D/world.js" | head -40
echo "=== world guardianTick ==="; grep -n "_guardianTick\|guardianPhase\|_fightTick" "$D/world.js" | head
echo "=== stance 620-680 ==="; sed -n '620,680p' "$D/world.js"
echo "=== recoil 500-600 ==="; sed -n '495,610p' "$D/world.js"
echo "=== displacement clamp search ==="; grep -n "displace\|clamp\|passable\|_monsterPassable\|wall" "$D/world.js" | head -80
