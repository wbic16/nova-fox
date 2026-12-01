#!/bin/bash
cd ~/nf-repo/builds/demo42 || exit 1
echo "== BLOCK table =="
sed -n '41,60p' world.js
echo "== BRUSHES =="
sed -n '1649,1680p' world.js
echo "== tryChisel =="
sed -n '3860,3935p' game3.js
echo "== tunnel boot read / apply =="
grep -n "tunnelRows\|applyTunnels\|tunnelCoord" game3.js | head -20
echo "== test3 head =="
sed -n '1,40p' test3.mjs
grep -c "check(\|test(" test3.mjs
