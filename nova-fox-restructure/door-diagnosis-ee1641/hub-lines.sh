#!/bin/bash
set +e
D=~/nf-consumer-ee1638/builds/demo145
grep -n "state.yaw = yawFacing\|Arrival faces the way home\|function yawFacing" $D/game3.js $D/world.js
grep -n "invulnUntil = performance.now() + 120000" $D/cdp_test3.mjs | head -3
sed -n '795,800p' $D/cdp_test3.mjs
grep -n "THE DOOR STANDS" $D/cdp_test3.mjs
grep -n "portal-arrival: yawFacing faces" $D/test3.mjs
grep -n "function crossThroughRift\|function beginTransit\|function riftStep\|function transitStep" $D/game3.js
