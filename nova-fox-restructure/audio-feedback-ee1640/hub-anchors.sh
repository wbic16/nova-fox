#!/bin/bash
set -u
cd ~/nf-audio-wt || exit 10
rm -rf builds/demo146
./copy-tree.sh builds/demo142 builds/demo146
cd builds/demo146 || exit 11
echo '===== sfx object ====='
line=$(grep -n 'const sfx = {' game3.js | head -1 | cut -d: -f1); echo "sfx at $line"
sed -n "${line},$((line+330))p" game3.js
