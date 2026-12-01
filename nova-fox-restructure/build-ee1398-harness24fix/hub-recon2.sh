#!/bin/bash
set +e
cd ~/nf-repo || exit 1
F=builds/demo78/cdp_test3.mjs
echo "=== walkThroughRift def + A2 comment (130-230) ==="
sed -n '130,230p' $F
echo "=== state.pos / state.x usage ==="
grep -n "state\.pos\|state\.x\b\|state\.yaw\|gravDir\|gravityState" $F | head -n 60
echo "=== teleportTo def in game3.js ==="
grep -n "teleportTo" builds/demo78/game3.js | head
echo "=== state fields near teleportTo ==="
grep -n "yaw" builds/demo78/game3.js | head -n 20
