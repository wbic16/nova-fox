#!/bin/bash
# F-GAME-52 recon 4 — doCross + portalDestInfo + portal effect sites
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== portal mentions in game3.js (functions) ==="
grep -n "portalDestInfo\|function doCross\|function openRift\|portalEffect\|onPortal\|state.portal\|PORTAL" game3.js | head -40
echo "=== portalDestInfo (game3.js 6660-6780) ==="
sed -n '6660,6780p' game3.js
