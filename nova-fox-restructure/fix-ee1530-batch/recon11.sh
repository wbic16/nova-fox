#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
sed -n '5940,5980p' test3.mjs
grep -n "spawnMonster\|riseMonster\|addMonster" world.js test3.mjs | head
