#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### GAME: monsterHurt 335-400"
sed -n '335,400p' game3.js
echo "##### GAME: bouncerSpring voice 515,545"
sed -n '515,545p' game3.js
echo "##### GAME: showSwing + swingT"
sed -n '7975,7995p' game3.js
grep -n "swingT" game3.js | head
