#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
grep -n 'mpHurt' game3.js | head -6
L=$(grep -n 'function mpHurt\|mpHurt(' game3.js | grep -v NOVA_FOX3 | head -1 | cut -d: -f1)
echo "line: $L"
sed -n "${L},+6p" game3.js
grep -n 'function isWarded' game3.js
sed -n "$(grep -n 'function isWarded' game3.js | cut -d: -f1),+8p" game3.js
