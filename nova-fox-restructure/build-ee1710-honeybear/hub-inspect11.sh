#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
sed -n '695,760p' "$D/world.js"
grep -n "monsterMaxHp\|MONSTER_STAGES\|STAGE_TICKS\|export const MONSTER_ACTIONS\|export function monsterAction" "$D/world.js" | head
grep -n "monsterMaxHp" "$D/test3.mjs" | head -3
sed -n '20,32p' "$D/test3.mjs"
