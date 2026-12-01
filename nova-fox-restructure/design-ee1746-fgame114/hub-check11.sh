#!/bin/bash
set +e
D=~/nf-ship-ee1743/builds/demo170
W=$D/world.js; G=$D/game3.js
grep -n "MONSTER_SPEED_CEILING\s*=\|MONSTER_CEILING_NORMAL\|MONSTER_CEILING_HARDCORE\|export const LIFE_N\|cellOfBlock" "$W" | head -20
grep -n "_monsterStepBack" "$W"
echo "=== playerBox/HALF game3 ==="; grep -n "function playerBox\|const HALF\|PHEIGHT =" "$G" | head; L=$(grep -n "function playerBox" "$G" | cut -d: -f1); [ -n "$L" ] && sed -n "$((L-6)),$((L+10))p" "$G"
echo "=== dungeonBlockAt line ==="; grep -n "function dungeonBlockAt\|function baseBlockAt\|export function isSolid" "$W"
echo "=== mesh placement from cell 6075,6095 ==="; sed -n '6075,6095p' "$G"
