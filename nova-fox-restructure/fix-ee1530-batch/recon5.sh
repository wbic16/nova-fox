#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
grep -n "lance\|Lance" world.js game3.js economy.js | grep -v "^.*://" | head -120
echo "=== narration ==="
sed -n '1280,1480p' game3.js
echo "=== stepJoy ==="
grep -n "stepJoy\|joyAnchor\|speakingId\|NARRATION" game3.js world.js | head -80
