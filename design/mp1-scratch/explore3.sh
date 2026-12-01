#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== BACKEND.base assignments / overrides ==="; grep -n "BACKEND.base\s*=\|base:" $D/game3.js | head; grep -n "phext.tech\|BACKEND" $D/probe-s2.mjs | head -20
echo "=== creature render 3200-3345 ==="; sed -n '3200,3245p' $D/game3.js
echo "=== what faces player 3315,3340 ==="; sed -n '3315,3345p' $D/game3.js
echo "=== g at 3420,3435 ==="; sed -n '3415,3435p' $D/game3.js
echo "=== fox builders ==="; grep -n "function.*[Ff]ox\|FoxMesh\|makeFox\|buildFox\|drawFox" $D/game3.js $D/forms.js $D/world.js | head -20
echo "=== render loop ==="; grep -n "requestAnimationFrame\|function animate\|function tick\|function frame" $D/game3.js | head -10
