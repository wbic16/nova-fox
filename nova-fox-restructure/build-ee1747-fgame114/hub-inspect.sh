#!/bin/bash
set -u
W=~/nf-build-ee1747/builds/demo171/world.js
T=~/nf-build-ee1747/builds/demo171/test3.mjs
echo "=== world exports / class ==="; grep -n "export" "$W" | head -30
echo "=== DUNGEON ==="; sed -n '445,475p' "$W"
echo "=== isSolid/BLOCK ==="; sed -n '40,70p' "$W"
echo "=== _monsterMove ==="; sed -n '2744,2960p' "$W"
