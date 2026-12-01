#!/bin/bash
set +e
D=~/nf-ship-ee1743/builds/demo170
W=$D/world.js; T=$D/test3.mjs; G=$D/game3.js
echo "=== _monsterMove + _monsterEnterable + _monsterPassable (2744-3130) ==="
sed -n '2744,3130p' "$W"
