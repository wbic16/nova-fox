#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
node test3.mjs > /tmp/base-test.txt 2>&1; echo "exit:$?"
tail -20 /tmp/base-test.txt
grep -E 'passed|failed' /tmp/base-test.txt | tail -5
echo "===MESA world grep==="
grep -n -i 'mesa\|MONSTER_ACCEL\|blind\|F-GAME-44\|behind' world.js | head -120
echo "===game mesa==="
grep -n -i 'mesa' game3.js | head -80
echo "===test mesa==="
grep -n -i 'mesa' test3.mjs | head -80
wc -l world.js game3.js test3.mjs
