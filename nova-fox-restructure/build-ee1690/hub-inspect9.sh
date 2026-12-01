#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
grep -n "650\|TICK_MS\|tickMs\|MS_PER_TICK" "$D/world.js" | head -20
grep -n "tickCount++\|tick()" "$D/world.js" | head
grep -n "650" "$D/game3.js" | head
echo "=== roar action world 3290-3350 ==="; sed -n '3290,3350p' "$D/world.js"
