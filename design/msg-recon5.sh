#!/bin/bash
cd ~/nf-repo/builds/demo42 || exit 1
echo "== world.js exports =="
grep -n "^export" world.js | head -60
echo "== block override / edits in world.js =="
grep -n "tunnelBlockAt\|override\|localEdits\|edits\b" world.js | head -30
echo "== queueEcoLine def =="
grep -n "function queueEcoLine\|ecoOutbox" game3.js | head -20
echo "== carve/chisel/shape verbs =="
grep -n "carve\|chisel\|shapeBlock\|shaping" game3.js | head -40
