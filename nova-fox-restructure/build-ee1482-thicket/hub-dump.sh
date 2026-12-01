#!/bin/bash
cd ~/nf-repo/builds/demo93 || exit 9
sed -n '6440,6562p' test3.mjs
echo "===REALM-ELVEN==="
grep -n '"elven"\|elven.*Elven\|Elven Path' world.js | head -20
grep -n "elven" test3.mjs | head -20
