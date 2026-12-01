#!/bin/bash
cd ~/nf-repo/builds/demo116 || exit 1
echo "=== REALMS coords ==="; sed -n '60,215p' world.js
echo "=== mixHex ==="; grep -n "export function mixHex" -A 8 world.js
echo "=== FACE_SHADE / FACES ==="; grep -n "FACE_SHADE\|const FACES" game3.js | head
sed -n '3990,4070p' game3.js
echo "=== animate loop 12123,12260 ==="; sed -n '12123,12280p' game3.js
echo "=== sandMeltCueAllowed world 1090,1110 ==="; sed -n '1090,1115p' world.js
echo "=== outbox/geometry writes in game3 ==="; grep -n "geoEdit\|outbox\|geometryLine" game3.js | head -n 40
echo "=== state pos ==="; grep -n "state\.pos\|foxPos\|playerPos" game3.js | head -n 30
