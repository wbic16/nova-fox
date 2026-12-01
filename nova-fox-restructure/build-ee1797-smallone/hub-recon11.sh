#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### sync scale computation"
grep -n "const s = \|let s = \|s = sub.monsterVisible\|scaleFor" game3.js | sed -n '1,10p'
sed -n '6690,6752p' game3.js
