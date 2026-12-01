#!/bin/bash
cd ~/nf-repo/builds/demo116 || exit 1
echo "=== BLOCK 35-60 ==="; sed -n '35,60p' world.js
echo "=== derivedPalette 250,335 ==="; sed -n '250,335p' world.js
echo "=== baseBlockAt 3850,3960 ==="; sed -n '3850,3960p' world.js
echo "=== buildChunkMesh 4570,4740 ==="; sed -n '4570,4740p' game3.js
echo "=== playBeat area 1300,1500 ==="; sed -n '1300,1500p' game3.js
echo "=== playBeat fn 1640,1760 ==="; sed -n '1640,1760p' game3.js
echo "=== sandmelt site 1850,1900 ==="; sed -n '1850,1900p' game3.js
echo "=== GUIDE_BEATS 8830,8920 ==="; sed -n '8830,8920p' game3.js
echo "=== chunk store / ensureChunk vars ==="; grep -n "chunkMeshes\|chunks\s*=\|chunkMap\|meshGroup" game3.js | head -n 60
echo "=== tick loop ==="; grep -n "requestAnimationFrame\|function tick\|function animate\|function frame" game3.js | head -n 40
