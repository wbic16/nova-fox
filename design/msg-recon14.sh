#!/bin/bash
cd ~/nf-env/areas/demo43/engine/integration || exit 1
sed -n '2620,2685p' test3.mjs
grep -n "function check\|let pass" test3.mjs | head -3
grep -n "baseBlockAt" world.js | head -3
sed -n '/^export function baseBlockAt/,/^}/p' world.js | head -30
