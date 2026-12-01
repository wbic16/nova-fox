#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
echo "=== sfx whistler 380-500 ==="; sed -n '380,500p' "$D/game3.js"
echo "=== buildMonsterMesh guardian ==="; grep -n "guardian" "$D/game3.js" | head -100
