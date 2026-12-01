#!/bin/bash
set +e
cd ~/nf-repo || exit 1
W=$(find builds/demo170 -name 'world.js' | head -1)
G=$(find builds/demo170 -name 'game3.js' | head -1)
T=$(find builds/demo170 -name 'test3.mjs' | head -1)
echo "W=$W G=$G T=$T"
echo "=== rush/slam/phase-transition in world.js ==="
grep -n "rush\|slam\|phaseTransition\|guardianPhase\|phase.*guardian\|guardian.*phase" "$W" | head -160
echo "=== recoil in world+game ==="
grep -n "recoil\|hitsTaken\|AGGRESSION" "$W" | head -120
grep -n "recoil" "$G" | head -60
echo "=== movement integration: velocity / position writes for monsters ==="
grep -n "\.vx\|\.vz\|m\.x +=\|m\.z +=\|m\.x =\|m\.z =\|pos\.x\|stepMonster\|tickMonster\|_tickFight\|monsterTick" "$W" | head -200
echo "=== body size / radius ==="
grep -n "radius\|bodyR\|halfExtent\|MONSTER.*SIZE\|size.*guardian\|guardian.*size\|width" "$W" | head -100
echo "=== test3 pins ==="
echo "counts:"; grep -c "_monsterPassable" "$T"; grep -c "_monsterMove" "$T"; grep -c "guardian" "$T"; grep -ci "wall" "$T"
grep -n "_monsterPassable\|_monsterMove" "$T" | head -80
grep -n "guardian" "$T" | head -120
