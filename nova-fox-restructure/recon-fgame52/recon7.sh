#!/bin/bash
# F-GAME-52 recon 7 — REALM_GEN table, realmGenParams, guards, palette fallback
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== REALM_GEN + realmGenParams (world.js 755-880) ==="
sed -n '755,880p' world.js
