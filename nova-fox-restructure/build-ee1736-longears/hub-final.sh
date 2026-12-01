#!/bin/bash
set -u
echo "== exo head =="
git -C ~/nf-repo ls-remote origin exo
git -C ~/nf-build-ee1736 rev-parse HEAD
git -C ~/nf-build-ee1736 status --porcelain | head
echo "== demo168 ship hashes (must match start) =="
sha256sum ~/nf-ship-ee1734/builds/demo168/index.html ~/nf-ship-ee1734/builds/demo168/game3.js ~/nf-ship-ee1734/builds/demo168/world.js ~/nf-ship-ee1734/builds/demo168/test3.mjs ~/nf-ship-ee1734/builds/demo168/build3.py ~/nf-ship-ee1734/builds/demo168/page3.html
echo "== demo169 hashes =="
D=~/nf-build-ee1736/builds/demo169
sha256sum $D/index.html $D/_built_module3.mjs $D/lite.html $D/world.js $D/game3.js $D/test3.mjs $D/build3.py $D/page3.html
grep -o "NF_SHIP_EE:[0-9]*" $D/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" $D/lite.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" $D/game3.js | sort | uniq -c
echo "== footprint vs demo168 (snapshot dirs excluded) =="
diff -rq ~/nf-ship-ee1734/builds/demo168 $D 2>/dev/null | grep -v "assets/" | head -20
echo "== build3/page3 identical =="
cmp ~/nf-ship-ee1734/builds/demo168/build3.py $D/build3.py && echo "build3.py identical"
cmp ~/nf-ship-ee1734/builds/demo168/page3.html $D/page3.html && echo "page3.html identical"
