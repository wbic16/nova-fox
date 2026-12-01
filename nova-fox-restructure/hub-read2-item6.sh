#!/bin/bash
D=~/nf-ship66/builds/demo66
echo "=== world 280-330 constants ==="; sed -n '280,330p' $D/world.js
echo "=== world 700-760 createScroll ==="; sed -n '700,760p' $D/world.js
echo "=== world 940-1130 tick monsters ==="; sed -n '940,1130p' $D/world.js
echo "=== world 1200-1400 count/pack/spawn/carry/visible/strike ==="; sed -n '1200,1400p' $D/world.js
echo "=== world 2020-2100 snare ==="; sed -n '2020,2100p' $D/world.js
echo "=== realms def ==="; grep -n "Ashfall\|ashfall\|REALMS\|id:" $D/world.js | head -n 80
