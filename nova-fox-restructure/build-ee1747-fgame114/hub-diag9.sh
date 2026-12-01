#!/bin/bash
set -u
G=~/nf-build-ee1747/builds/demo171/game3.js
grep -n "monsterWorldPos" "$G" | head -3
sed -n '6075,6095p' "$G"
grep -n "function playerBox\|const HALF\|PHEIGHT" "$G" | head -5
sed -n '6913,6930p' "$G"
