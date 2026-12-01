#!/bin/bash
set -u
echo "=== #16 lines 200-220 ==="; sed -n '200,220p' /tmp/demo35-ee1048-console.log
echo "=== #13 lines 200-220 ==="; sed -n '200,220p' /tmp/demo35-ee1041-console.log 2>/dev/null || ls /tmp/demo35*
echo "=== teleportTo body ==="
cd /home/wbic16/nf-repo/builds/demo35
sed -n '5895,5925p' game3.js
echo "=== moveHorizontal ==="
awk '/^function moveHorizontal/,/^}/' game3.js | head -60
awk '/^function moveAxis/,/^}/' game3.js | head -60
