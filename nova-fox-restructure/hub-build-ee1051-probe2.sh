#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo35 || exit 99
echo "=== openRift ==="; grep -n 'function openRift\|function closeRift\|function updatePlayer\|WALK\|SPEED\|speed\|dt' game3.js | head -120
echo "=== openRift body ==="; awk '/^function openRift/,/^}/' game3.js | head -120
echo "=== closeRift body ==="; awk '/^function closeRift/,/^}/' game3.js | head -40
echo "=== main loop / updatePlayer dt ==="; grep -n 'requestAnimationFrame\|performance.now\|dt =\|dt=\|Math.min.*dt\|clamp' game3.js | head -80
