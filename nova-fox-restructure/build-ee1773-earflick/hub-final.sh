#!/bin/bash
set -x
cd ~/nf-build-ee1773 || exit 9
echo "HEAD=$(git rev-parse HEAD)"
echo "BRANCH=$(git branch --show-current)"
git status --porcelain
cd ~/nf-repo; echo "ORIGIN_EXO=$(git rev-parse origin/exo)"; echo "LSREMOTE=$(git ls-remote origin exo)"
cd ~/nf-build-ee1773/builds/demo175
sha256sum index.html lite.html game3.js test3.mjs world.js build3.py page3.html _built_module3.mjs
ls -l index.html lite.html game3.js test3.mjs
grep -c 'NF_SHIP_EE:1768' index.html lite.html game3.js; grep -o 'NF_SHIP_EE:[0-9]*' game3.js index.html lite.html | sort | uniq -c
grep -c 'NF_SHIP_EE' index.html lite.html game3.js
echo "--- diff vs demo174 (snapshot excluded) ---"
diff -rq ~/nf-ship-ee1768/builds/demo174 ~/nf-build-ee1773/builds/demo175 -x 'assets' 2>&1 | head -40
cmp ~/nf-ship-ee1768/builds/demo174/build3.py build3.py && echo "build3.py IDENTICAL"
cmp ~/nf-ship-ee1768/builds/demo174/page3.html page3.html && echo "page3.html IDENTICAL"
cmp ~/nf-ship-ee1768/builds/demo174/world.js world.js && echo "world.js IDENTICAL"
echo "--- demo174 untouched ---"
sha256sum ~/nf-ship-ee1768/builds/demo174/index.html ~/nf-ship-ee1768/builds/demo174/game3.js ~/nf-ship-ee1768/builds/demo174/test3.mjs
echo "--- game diff ---"
diff ~/nf-ship-ee1768/builds/demo174/game3.js game3.js || true
echo "--- test diff ---"
diff ~/nf-ship-ee1768/builds/demo174/test3.mjs test3.mjs || true
