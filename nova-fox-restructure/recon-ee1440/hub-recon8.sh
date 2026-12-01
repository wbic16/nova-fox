#!/bin/bash
# Read-only recon pass 8 (final): standFeetY, interpretLock SOS gating, free stops
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. standFeetY body ==="
awk '/function standFeetY/,/^}/' game3.js | head -35
echo "=== B. interpretLock region (gdial.js 180,245) ==="
sed -n '180,245p' gdial.js
echo "=== C. FREE_MAG / FREE_FREQ ==="
grep -n "FREE_MAG\|FREE_FREQ" gdial.js | head -8
