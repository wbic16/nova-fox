#!/bin/bash
set -u
D=~/nf-build-ee1721/builds/demo165
grep -n "tunnelProgress" $D/game3.js | head
sed -n '40,90p' $D/game3.js
grep -n "from \"./world.js\"\|from './world.js'" $D/game3.js
awk 'NR>=55 && NR<=90' $D/game3.js | cat -n
