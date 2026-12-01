#!/bin/bash
cd ~/nf-env/areas/demo43/builds/demo43 || exit 1
echo "== boot reads =="
sed -n '1440,1480p' game3.js
echo "== tunnel merge/apply =="
sed -n '1606,1660p' game3.js
echo "== playerName =="
grep -n "const playerName\|let playerName\|playerName =" game3.js | head -5
