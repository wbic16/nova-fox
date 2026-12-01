#!/bin/bash
cd ~/nf-repo/builds/demo116 || exit 1
echo "=== world exports / baseBlockAt ==="
grep -n "baseBlockAt\|function heightAt\|REALM_GEN\|realmCoord\|SANDSTONE\|SAND" world.js | head -n 120
echo "=== wg7 palette ==="
grep -n "wg7\|palette\|accent\|function.*[Pp]alette\|K(" world.js | head -n 80
echo "=== BLOCK table ==="
grep -n "BLOCK\s*=\|BLOCKS\|const BLOCK" world.js game3.js | head
echo "=== game3 mesh/material ==="
grep -n "vertexColors\|VertexColors\|MeshLambert\|MeshStandard\|MeshBasic\|color.*attribute\|setAttribute.*color\|BufferGeometry\|remesh\|buildChunk\|meshChunk" game3.js | head -n 100
echo "=== monster state beside world ==="
grep -n "monsters\s*=\|monsterState\|const monsters\|let monsters" game3.js | head -n 40
echo "=== guide beats ==="
grep -n "playBeat\|BEAT" game3.js | head -n 100
echo "=== test harness head ==="
head -n 80 test3.mjs
