#!/bin/bash
set +e
D=~/nf-ship-ee1743/builds/demo170
W=$D/world.js
echo "=== HALL/DUNGEON grep ==="; grep -n "DUNGEON\|HALL_\|Hall\b\|hallRect\|hallBounds\|HALL" "$W" | head -100
echo "=== solid helpers ==="; grep -n "solidAt\|geoBlockAt\|groundHeightAt\|heightAt\|isSolid\|blockAt" "$W" | head -100
echo "=== gx/gy direct writes (guardian spawn/teleport bypass?) ==="; grep -n "\.gx =\|\.gy =\|gx:\|gy:" "$W" | head -100
echo "=== guardian context 2100-2250 ==="; sed -n '2100,2250p' "$W"
