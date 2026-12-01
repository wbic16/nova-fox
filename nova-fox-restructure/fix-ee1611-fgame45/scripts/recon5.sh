#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 1
echo "=== test identity section 11580,11660"
sed -n '11580,11670p' test3.mjs
echo "=== imports identity in test 60,90"
sed -n '60,90p' test3.mjs
echo "=== renderBoard calls"
grep -n "renderEco()\|function renderBoard\|openBoard" game3.js | head -n 40
echo "=== identity.js 1,130 head"
sed -n '100,155p' identity.js
