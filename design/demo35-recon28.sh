#!/bin/bash
# Read stepDashCombat + applyStrikeHit + tryDash as built in the demo35 area.
G=/home/wbic16/nf-env/areas/demo35/engine/integration/game3.js
grep -n "stepDashCombat\|applyStrikeHit\|dashHitDone" "$G" | head -20
echo ---
awk '/function stepDashCombat/,/^}/' "$G"
echo ---
awk '/function applyStrikeHit/,/^}/' "$G" | head -40
