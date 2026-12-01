#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== tick call site 7120-7160 ====="
sed -n '7120,7160p' $A/game3.js
echo "===== palette table ====="
grep -n 'void:' $A/game3.js | head -12
echo "===== probe-1034 head ====="
head -60 $A/probe-1034.mjs
echo "===== test3 imports ====="
head -30 $A/test3.mjs
grep -c 'assert\|check(' $A/test3.mjs | head -1
