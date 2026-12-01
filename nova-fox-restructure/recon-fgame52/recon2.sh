#!/bin/bash
# F-GAME-52 recon 2 — REALMS table + PORTAL_CODES + chordTarget body
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== REALMS (world.js 80-165) ==="
sed -n '80,165p' world.js
echo "=== PORTAL_CODES + helpers (world.js 165-260) ==="
sed -n '165,260p' world.js
