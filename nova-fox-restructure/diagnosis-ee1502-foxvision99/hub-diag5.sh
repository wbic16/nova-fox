#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== WITHE delta 22f0e0a..2534bfe ==="
git log --oneline 22f0e0a..2534bfef98af0fa06649786043af8390b479f1fe
git diff --stat 22f0e0a..2534bfef98af0fa06649786043af8390b479f1fe | tail -30
echo "--- name-only ---"
git diff --name-only 22f0e0a..2534bfef98af0fa06649786043af8390b479f1fe
echo "=== per-file diff inside demo96 tree (strip tree prefix) ==="
git diff 22f0e0a..2534bfef98af0fa06649786043af8390b479f1fe -- builds/demo96/game3.js builds/demo95/game3.js | head -5
# Determine base tree name
git diff --name-only 22f0e0a..2534bfe | sed 's|/[^/]*$||' | sort | uniq -c
echo "=== hunk headers for game/world/cdp/test files in delta ==="
git diff 22f0e0a..2534bfe | grep -E "^diff --git|^@@" | head -120
echo "=== delta touches foxVision/Keeper/phase? ==="
git diff 22f0e0a..2534bfe | grep -iE "^\+.*(foxVision|Keeper|out of phase|phase)" | head -40
echo "(empty above = no added line mentions those)"
echo "=== withe in demo96 ==="
grep -rn "withe" builds/demo96/world.js builds/demo96/game3.js builds/demo96/cdp_test3.mjs builds/demo96/test3.mjs 2>/dev/null | head -120
echo "=== withe spawn realm / scroll condition ==="
grep -n -B3 -A3 "withe" builds/demo96/world.js | head -120
