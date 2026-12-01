#!/bin/bash
# F-GAME-52 recon 1 — portal code tables + chordTarget (demo82, hub)
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== files ==="
ls -la world.js game3.js gdial.js 2>/dev/null
echo "=== PORTAL_CODES in world.js ==="
grep -n "PORTAL_CODES" world.js | head -20
echo "=== chordTarget def ==="
grep -n "chordTarget" world.js game3.js | head -20
echo "=== realm id lists ==="
grep -n "DIAL_REALMS\|PORTAL_ORDER\|REALM_IDS\|const REALMS" world.js | head -20
