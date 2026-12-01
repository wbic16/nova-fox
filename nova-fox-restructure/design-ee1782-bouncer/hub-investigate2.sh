#!/bin/bash
set -u
C=4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c
cd ~/nf-repo || exit 1
W=/tmp/nf176
mkdir -p $W
for f in world.js game3.js test3.mjs; do git show $C:builds/demo176/$f > $W/$f 2>/dev/null; done
wc -l $W/world.js $W/game3.js $W/test3.mjs
echo "===== SUBSPACE hits world.js ====="
grep -n -i "subspace" $W/world.js | head -n 300
echo "===== SUBSPACE hits game3.js ====="
grep -n -i "subspace" $W/game3.js | head -n 300
echo "===== SUBSPACE hits test3.mjs ====="
grep -n -i "subspace" $W/test3.mjs | head -n 200
echo "===== BOUNCER/TIGGER/PIGLET/SMALL ONE hits all ====="
for f in world.js game3.js test3.mjs; do echo "-- $f"; grep -n -i "bouncer\|tigger\|piglet\|small one\|smallone" $W/$f | head -n 50; echo "count: $(grep -c -i 'bouncer\|tigger\|piglet' $W/$f)"; done
echo "===== KIND ids: MONSTER tables world.js ====="
grep -n "MONSTER_\|KIND\|kind:" $W/world.js | head -n 400
