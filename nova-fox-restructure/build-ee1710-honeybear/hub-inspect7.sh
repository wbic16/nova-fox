#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
echo "=== game3 world imports ==="; grep -n "CAPTAIN_HEAD_BASE_D\|WHISTLER_HEAD_D" "$D/game3.js" | head; sed -n '1,120p' "$D/game3.js" | grep -n "from" | head
grep -n "whistlerGesturePhase" "$D/game3.js" | head -3
echo "=== sfx whistler/captain ==="; grep -n "whistlerWhistle\|captainHeldNote\|captainPegStrike\|captainRoar\|captainBreath" "$D/game3.js" | head -20
echo "=== cuteMotion ==="; grep -n "function cuteMotion" "$D/game3.js"
echo "=== stance world ==="; grep -n "monsterThreatStance\|THREAT_STANCE" "$D/world.js" | head -20
