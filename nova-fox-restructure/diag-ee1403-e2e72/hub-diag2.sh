#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== HEAD / log ==="
git rev-parse HEAD; git log --oneline -5
echo "=== diff -rq demo79 demo80 ==="
diff -rq builds/demo79 builds/demo80
echo "=== diff -rq demo78(l angle) : demo78 is landed workshop, demo79 is prior - diff demo78 vs demo79 ==="
diff -rq builds/demo78 builds/demo79
echo "=== sha256 demo79 vs demo80 all files ==="
for f in world.js game3.js page3.html test3.mjs index.html _built_module3.mjs cdp_test3.mjs lite.html economy.js; do echo "-- $f"; sha256sum builds/demo79/$f builds/demo80/$f builds/demo78/$f 2>&1; done
echo "=== git show db210fb stat ==="
git show --stat db210fb | head -n 40
echo "=== workshop delta world.js diff (demo79 world vs demo80 world) ==="
diff -u builds/demo79/world.js builds/demo80/world.js > /tmp/d1403-world.diff; wc -l /tmp/d1403-world.diff; cat /tmp/d1403-world.diff
echo "=== workshop delta game3.js diff ==="
diff -u builds/demo79/game3.js builds/demo80/game3.js > /tmp/d1403-game.diff; wc -l /tmp/d1403-game.diff; cat /tmp/d1403-game.diff
