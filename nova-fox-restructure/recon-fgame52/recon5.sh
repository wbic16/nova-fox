#!/bin/bash
# F-GAME-52 recon 5 — doCross body + portal arrival effects
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== doCross (game3.js 7341-7560) ==="
sed -n '7341,7560p' game3.js
