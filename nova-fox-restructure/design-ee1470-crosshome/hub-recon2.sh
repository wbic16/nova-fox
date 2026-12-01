#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo92
echo "===GAME openRift / tune / teleportTo==="
grep -n "function openRift\|openRift\|function teleportTo\|teleportTo\s*=\|playTune\|bridge.*tune\|149\|1-4-9\|note.*tune\|tune" "$T/game3.js" | head -200
echo "===GAME keys / movement==="
grep -n "KeyW\|keysDown\|keydown\|keyup\|pressed\|movement\|updatePlayer\|pointerLock\|document.hasFocus\|blur\|focus" "$T/game3.js" | head -300
echo "===GAME state def==="
grep -n "const state\|state = {\|rift:\|transit:" "$T/game3.js" | head -60
echo "===WORLD transit/rift==="
grep -n "transit\|openRift\|rift" "$T/world.js" | head -120
