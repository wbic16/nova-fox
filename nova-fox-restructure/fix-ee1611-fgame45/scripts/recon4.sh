#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 1
echo "=== identity.js 190-330"
sed -n '190,330p' identity.js
echo "=== game3 2050,2110"
sed -n '2050,2110p' game3.js
echo "=== game3 9900,9975 renderIdentity + call sites"
sed -n '9900,9975p' game3.js
grep -n "renderIdentity\|playerName =" game3.js | head -n 80
echo "=== playerName def"
grep -n "playerName" game3.js | head -n 80
echo "=== isGenerator"
grep -n "function isGenerator\|isGenerator =" game3.js economy.js | head
sed -n '272,300p' identity.js
