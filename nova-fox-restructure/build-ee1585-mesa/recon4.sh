#!/bin/bash
cd ~/nf-repo/builds/demo114
grep -n "Star Lance" test3.mjs | head -20
sed -n '2400,2420p' world.js
grep -n "strikeMonster" world.js | head
sed -n '2470,2525p' world.js
