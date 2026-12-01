#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 9
grep -n 'kind === "thicket"\|kind === "reach"\|kind === "withe"' game3.js | sed -n '1,12p'
echo "########## mesh branches region"
awk 'NR>=5180 && NR<=5340 && (/if \(kind ===/ || /body\.scale/ || /body\.position\.y/ || /eye/)' game3.js | head -60
echo "########## test3 imports L1,40"
sed -n '1,40p' test3.mjs
echo "########## mesa test section head"
grep -n "mesa:" test3.mjs | head -5
grep -n "pillar:" test3.mjs | head -3
