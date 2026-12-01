#!/bin/bash
set +e
cd ~/nf-repo/builds/demo78 || exit 1
echo "=== teleportTo definition ==="
grep -n "teleportTo" game3.js | head
grep -n "function teleportTo\|teleportTo:" game3.js | head
awk '/teleportTo\(x, y\)|teleportTo =|function teleportTo/{found=NR} found && NR>=found && NR<=found+25' game3.js | head -n 60
echo "=== yaw set sites near crossings in harness ==="
grep -n "state.yaw" ../demo78/cdp_test3.mjs | head -n 30
echo "=== rift spawn heading comment/code ==="
grep -n "rift.*ahead\|ahead.*rift\|spawnRift\|openRift" game3.js | head -n 20
echo "=== game files identical demo77 vs demo78? ==="
cd ~/nf-repo
for f in game3.js world.js test3.mjs index.html lite.html page3.html; do if [ -f builds/demo77/$f ]; then sha256sum builds/demo77/$f builds/demo78/$f; fi; done
diff -rq builds/demo77 builds/demo78
