#!/bin/bash
set +e
D=~/nf-consumer-ee1638/builds/demo145
echo "=== yawFacing def ==="
grep -n "function yawFacing\|yawFacing =" $D/game3.js $D/world.js $D/*.js 2>/dev/null | head
grep -n -A4 "function yawFacing" $D/game3.js
echo "=== F52 unit pins on arrival yaw in test3.mjs ==="
grep -n "yaw\|faces the way home\|arrival" $D/test3.mjs | grep -i "f-game-52\|1617\|yaw\|faces" | head -n 60
sed -n '/F-GAME-52 slice 1/,/^}/p' $D/test3.mjs | head -n 120
echo "=== demo141 (pre-F52, nf-repo old lineage) doCross viaLink yaw? ==="
for T in ~/nf-repo/builds/demo141 ~/nf-repo/builds/demo142 ~/nf-repo/builds/demo126; do echo "-- $T exists: $([ -d $T ] && echo YES || echo NO)"; if [ -d $T ]; then grep -c "yawFacing" $T/game3.js; grep -n "Arrival faces" $T/game3.js | head -2; grep -n "yaw += Math.PI" $T/cdp_test3.mjs; sha256sum $T/cdp_test3.mjs $T/game3.js 2>/dev/null; fi; done
echo "=== cdp standing return lines in demo145 (exact) ==="
grep -n "yaw += Math.PI\|faceTheRing" $D/cdp_test3.mjs
sed -n '870,945p' $D/cdp_test3.mjs
echo "=== Jenkins 127 identification from prior windows ==="
grep -rn "127" ~/nf-repo/builds/demo141/test3.mjs 2>/dev/null | head -1
