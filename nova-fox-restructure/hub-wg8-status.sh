#!/bin/bash
set -u
cd ~/nf-wg8 || exit 1
echo "HEAD=$(git rev-parse HEAD)"
git status --short
echo "--- diff stat vs 88d9e9c ---"
git diff --stat 88d9e9cd7478dcd3885f00f9b10d4a583cafd072
echo "--- diff names ---"
git diff --name-only 88d9e9cd7478dcd3885f00f9b10d4a583cafd072
echo "--- wg8 tests in test3 ---"
grep -n "wg8-" builds/demo72/test3.mjs
echo "--- world wg8 lines 700-810 ---"
sed -n '660,815p' builds/demo72/world.js
