#!/bin/bash
set +e
D=~/nf-ship-ee1743/builds/demo170
W=$D/world.js; G=$D/game3.js; T=$D/test3.mjs
echo "=== baseBlockAt dungeon/hall 5050,5230 ==="; sed -n '5050,5230p' "$W"
echo "=== where _guardianTick called / guardian in tick ==="; grep -n "_guardianTick\|kind === \"guardian\"" "$W" | head -40
echo "=== fox collides 6920,7000 game3 ==="; sed -n '6920,7000p' "$G"
echo "=== test substep 5500,5560 ==="; sed -n '5500,5560p' "$T"
echo "=== guardian mesh build 5145,5180 + scale context ==="; sed -n '5145,5185p' "$G"; sed -n '6170,6230p' "$G"
echo "=== dungeonBlock / hall pillars in gen ==="; grep -n "pillar\|column\|pedestal\|deepStone" "$W" | sed -n '1,60p'
