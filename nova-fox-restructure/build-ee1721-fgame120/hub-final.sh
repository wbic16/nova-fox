#!/bin/bash
set -u
cd ~/nf-build-ee1721
echo "== exo =="
git -C ~/nf-ship-ee1717 ls-remote origin exo
git rev-parse HEAD; git branch --show-current; git status --porcelain | head
echo "== REBASE-NEEDED =="
for d in ~/nf-repo ~/nf-ship-ee1717 ~/nf-build-ee1721; do echo "-- $d"; grep -l "REBASE-NEEDED" $d/*.md 2>/dev/null || echo none; done
echo "== demo165 hashes+sizes =="
cd builds/demo165 && sha256sum index.html lite.html game3.js world.js test3.mjs build3.py page3.html _built_module3.mjs && wc -c index.html lite.html _built_module3.mjs game3.js world.js test3.mjs
echo "== NF_SHIP_EE counts demo165 =="
for f in index.html lite.html game3.js; do echo "$f: $(grep -o 'NF_SHIP_EE:1717' $f | wc -l) x 1717, other: $(grep -o 'NF_SHIP_EE:[0-9]*' $f | grep -v 1717 | wc -l)"; done
echo "== demo164 untouched =="
sha256sum ~/nf-ship-ee1717/builds/demo164/index.html ~/nf-ship-ee1717/builds/demo164/lite.html ~/nf-ship-ee1717/builds/demo164/game3.js ~/nf-ship-ee1717/builds/demo164/world.js ~/nf-ship-ee1717/builds/demo164/test3.mjs ~/nf-ship-ee1717/builds/demo164/build3.py ~/nf-ship-ee1717/builds/demo164/page3.html ~/nf-ship-ee1717/builds/demo164/_built_module3.mjs
echo "== delta footprint demo164 -> demo165 (excl assets) =="
diff -rq ~/nf-ship-ee1717/builds/demo164 builds/demo165 2>/dev/null | grep -v "assets/" || true
diff -rq ~/nf-ship-ee1717/builds/demo164 . 2>/dev/null | head -3 || true
echo "== cmp build3/page3 =="
cmp ~/nf-ship-ee1717/builds/demo164/build3.py build3.py && echo "build3.py identical"
cmp ~/nf-ship-ee1717/builds/demo164/page3.html page3.html && echo "page3.html identical"
