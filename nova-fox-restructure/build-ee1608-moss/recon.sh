#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 9
echo "########## world.js fight tables 380-575"
sed -n '380,575p' world.js
echo "########## world.js shared lists 2025,2100"
sed -n '2025,2100p' world.js
echo "########## world.js 2255,2280"
sed -n '2255,2280p' world.js
echo "########## world.js realmSurfaceCount 2485,2570"
sed -n '2485,2570p' world.js
echo "########## world.js spawnMonster+visible+strike 2600,2860"
sed -n '2600,2860p' world.js
echo "########## world.js riseKind 1615,1660"
sed -n '1615,1660p' world.js
echo "########## world.js rises 3670,3870"
sed -n '3670,3870p' world.js
