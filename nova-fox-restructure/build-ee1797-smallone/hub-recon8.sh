#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### GAME: bouncer mesh branch"
sed -n '6055,6135p' game3.js
echo "##### GAME: mesh group scale handling (generic start)"
grep -n "group.scale\|g.scale\|\.scale\.setScalar" game3.js | head -20
echo "##### TEST: imports head"
grep -n "BOUNCER_\|bouncerRises\|from \"./world.js\"\|from './world.js'" test3.mjs | head -20
sed -n '1,40p' test3.mjs
