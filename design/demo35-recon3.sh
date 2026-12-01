#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== build3.py ====="
cat $A/build3.py
echo "===== narration sources in tree ====="
find ~/nf-env/areas/demo35 -name '*.mp3' | head -5
find ~/nf-env/areas/demo35 -type d -name '*narrat*'
ls $A/assets/
echo "===== stamp ====="
grep -n 'NF_SHIP_EE' $A/game3.js | head -3
echo "===== guardian in game3 ====="
grep -n 'uardian' $A/game3.js | head -40
