#!/bin/bash
A=/home/wbic16/nf-env/areas/demo35/engine/integration
echo "===== game3 head ====="
sed -n '1,40p' $A/game3.js
echo "===== world.js export style ====="
grep -n 'export ' $A/world.js | head -8
grep -n 'window\.\|globalThis\.' $A/world.js | head -5
echo "===== build3 module handling ====="
grep -n 'world\|import\|export' $A/../build3.py 2>/dev/null | head -10
ls $A/..
