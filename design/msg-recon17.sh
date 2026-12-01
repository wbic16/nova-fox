#!/bin/bash
cd ~/nf-env/areas/demo43/engine/integration || exit 1
sed -n '8530,8545p' game3.js
grep -n "regenerateChunk\b" game3.js | head -2
grep -n "function chunkKey\|const state = " game3.js | head -3
