#!/bin/bash
set -u
C=07369836a7a2ccac2c01de9a1aa102662d1c3018
WT=~/nf-ship-ee1768
echo "WT HEAD:"; git -C $WT rev-parse HEAD 2>&1; ls $WT/builds/demo174/game3.js $WT/builds/demo174/test3.mjs 2>&1
G=$WT/builds/demo174/game3.js
T=$WT/builds/demo174/test3.mjs
echo "=== _lastSoundAt whole tree at stamp (git grep) ==="
git -C ~/nf-repo grep -n "_lastSoundAt" $C -- 2>&1 || echo "git grep exit $?"
echo "=== _lastSoundAt in WT demo174 ==="
grep -rn "_lastSoundAt" $WT/builds/demo174/ 2>&1
echo "=== syncPrince definition search ==="
grep -n "syncPrince\|princeEar\|earFlick\|ear.*flick\|_lastSoundAt\|PRINCE_EAR\|ear" $G | head -n 200
echo "=== prince: in test ==="
grep -n "prince" $T | head -n 300
