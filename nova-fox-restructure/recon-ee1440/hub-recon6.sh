#!/bin/bash
# Read-only recon pass 6: dialArrive, interpretLock gating, doJump, surfaceY
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. dialArrive body ==="
awk '/function dialArrive/,/^}/' game3.js | head -50
echo "=== B. interpretLock lock gates (gdial.js) ==="
grep -n "unlocked\|locked" gdial.js | head -25
echo "=== C. doJump body ==="
awk '/function doJump/,/^}/' game3.js | head -30
echo "=== D. surfaceY in world.js ==="
grep -n "surfaceY" world.js | head -10
echo "=== E. openRift placement checks ==="
awk '/function openRift/,/^}/' game3.js | head -45
