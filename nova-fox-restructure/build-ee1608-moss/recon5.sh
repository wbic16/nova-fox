#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 9
echo "### elven realm def"
grep -n '"elven"' world.js | head -5
grep -n 'elven' world.js | grep -i 'seed\|name:' | head -5
echo "### stratum pace/stalker checks"
awk '/== THE STRATUM ==/,/== THE THICKET ==/' test3.mjs | grep -n "stalker\|pace\|cells in\|stageStratum\|gx ===" | head -20
echo "### stratum movement block"
awk '/== THE STRATUM ==/,/== THE THICKET ==/' test3.mjs | sed -n '/stageStratum\|const stage/,+22p' | head -40
