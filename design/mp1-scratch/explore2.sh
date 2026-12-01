#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== BACKEND block ==="; sed -n '1242,1300p' $D/game3.js
echo "=== player name ==="; grep -n "playerName\|displayName\|BACKEND.name\|whoami\|myName" $D/game3.js | head -20
echo "=== realm state ==="; grep -n "currentRealm\|state.realm\|realmId" $D/game3.js | head -25
echo "=== player position ==="; grep -n "player.pos\|playerPos\|state.pos\b\|pos: { x" $D/game3.js | head -25
echo "=== heading/yaw ==="; grep -n "player.yaw\|state.yaw\|yaw:" $D/game3.js | head -15
