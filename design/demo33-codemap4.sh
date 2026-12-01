#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== setOverride callers in game3 =="
grep -n 'setOverride\|applyLog\|ingest\|readBack\|replay' $A/game3.js | head -20
echo "== sfx definition =="
grep -rn 'const sfx\|sfx = {\|export const sfx' $A/*.js $A/page3.html | head -5
grep -n 'portal()\|contactNoise\|powerup()' $A/game3.js | head -8
echo "== RIFT_RANGE / WARP consts =="
grep -n 'RIFT_RANGE\|RIFT_CARRY_RANGE\|const SCROLL\|const CHUNK' $A/game3.js $A/world.js | head -10
echo "== demo29 riftStep transit guard =="
grep -n 'state.transit' /tmp/d29-game3.js | head -20
echo "== BLOCK enum =="
grep -n 'export const BLOCK' -A 15 $A/world.js | head -20
