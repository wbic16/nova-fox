#!/bin/bash
set -u
W=~/nf-build-ee1747/builds/demo171/world.js
T=~/nf-build-ee1747/builds/demo171/test3.mjs
echo "=== _monsterPassable + recoil ==="; sed -n '2960,3060p' "$W"
echo "=== baseBlockAt ==="; sed -n '5040,5180p' "$W"
echo "=== guardian spawn / hp ==="; grep -n "guardian" "$W" | head -60
