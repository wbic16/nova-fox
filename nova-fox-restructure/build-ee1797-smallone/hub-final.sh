#!/bin/bash
set -u
cd ~/nf-build-ee1797 || exit 1
echo "=== diff stat demo178 -> demo179 (source files) ==="
for f in world.js game3.js test3.mjs build3.py page3.html; do
  echo "--- $f"
  diff builds/demo178/$f builds/demo179/$f | grep -c "^<" | sed 's/^/removed: /'
  diff builds/demo178/$f builds/demo179/$f | grep -c "^>" | sed 's/^/added: /'
done
echo "=== hashes demo179 ==="
cd builds/demo179
sha256sum index.html lite.html world.js game3.js test3.mjs build3.py page3.html
echo "=== NF_SHIP_EE counts (must be exactly 1x 1792 each) ==="
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" game3.js | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" _built_module3.mjs | sort | uniq -c
echo "=== node --check built module ==="
node --check _built_module3.mjs && echo "built module check OK"
node --check world.js && echo "world.js check OK"
node --check test3.mjs && echo "test3.mjs check OK"
echo "=== smallone pin count ==="
grep -c 'check("smallone:' test3.mjs
grep -c 'check("bouncer:' test3.mjs
echo "=== demo178 in this worktree untouched (vs stamp hashes) ==="
cd ~/nf-build-ee1797
sha256sum builds/demo178/index.html builds/demo178/world.js builds/demo178/game3.js builds/demo178/test3.mjs
echo "=== prince ear-flick writers still exactly 3 ==="
grep -c "_lastSoundAt = performance.now()" builds/demo179/game3.js
grep -n "_lastSoundAt" builds/demo179/game3.js | head
