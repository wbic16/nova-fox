#!/bin/bash
# Read-only recon pass 4: dial lock/cross, guardian exposure cycle, block query exports, Joy
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. toggleDial (game3.js 7800,7840) ==="
sed -n '7800,7840p' game3.js
echo "=== B. doCross region (game3.js 7290,7420) ==="
sed -n '7290,7420p' game3.js
echo "=== C. the inside function (game3.js 8405,8440) ==="
sed -n '8405,8440p' game3.js
echo "=== D. _guardianTick exposure cycle (world.js 2296,2400) ==="
sed -n '2296,2400p' world.js
echo "=== E. guardian hp comment (world.js 2065,2080) ==="
sed -n '2065,2080p' world.js
echo "=== F. block query exports ==="
grep -n "^export" world.js | tail -30
grep -n "function blockAt\|function baseBlockAt\|blockAt(" world.js | head -15
echo "=== G. Joy in game3.js ==="
grep -n "joy\|Joy" game3.js | head -70
