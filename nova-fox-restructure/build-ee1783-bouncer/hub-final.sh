#!/bin/bash
set -u
cd ~/nf-build-ee1783 || exit 1
echo "=== diff stat demo176 -> demo177 (source files) ==="
for f in world.js game3.js test3.mjs build3.py page3.html; do
  echo "--- $f"
  diff builds/demo176/$f builds/demo177/$f | grep -c "^<" | sed 's/^/removed: /'
  diff builds/demo176/$f builds/demo177/$f | grep -c "^>" | sed 's/^/added: /'
done
echo "=== hashes demo177 ==="
cd builds/demo177
sha256sum index.html lite.html world.js game3.js test3.mjs build3.py page3.html
echo "=== NF_SHIP_EE counts ==="
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" game3.js | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" _built_module3.mjs | sort | uniq -c
echo "=== demo176 in this worktree untouched (vs stamp hashes) ==="
cd ~/nf-build-ee1783
sha256sum builds/demo176/world.js builds/demo176/game3.js builds/demo176/test3.mjs builds/demo176/index.html
echo "=== git status ==="
git status --porcelain | head -20
echo "=== exo still at base? ==="
git ls-remote origin exo
git rev-parse HEAD
