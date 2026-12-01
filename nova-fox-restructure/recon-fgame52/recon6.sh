#!/bin/bash
# F-GAME-52 recon 6 — realm generation: realmGenParams, REALM_GEN, workshop guards
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== realmGenParams def ==="
grep -n "function realmGenParams\|const REALM_GEN\|REALM_GEN =\|TUNNEL_BLOCKS" world.js | head
echo "=== workshop mentions in world.js ==="
grep -n "workshop" world.js | head -40
