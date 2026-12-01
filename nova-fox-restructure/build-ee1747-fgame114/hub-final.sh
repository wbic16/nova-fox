#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
cp /tmp/world-fixed.js world.js
sha256sum world.js
grep -c "GUARDIAN_BODY_HALF_BLOCKS" world.js
for f in world.js game3.js test3.mjs build3.py page3.html ideas.js economy.js forms.js; do node --check "$f" && echo "check OK $f"; done 2>&1 | grep -v "^$" | head -20
python3 build3.py > /tmp/build-final.log 2>&1; echo "build_exit=$?"
python3 build3.py --lite > /tmp/build-lite-final.log 2>&1; echo "build_lite_exit=$?"
tail -2 /tmp/build-final.log; tail -2 /tmp/build-lite-final.log
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
node test3.mjs > /tmp/unit-final.log 2>&1; echo "unit_exit=$?"
tail -2 /tmp/unit-final.log
grep -c "ok  fgame114" /tmp/unit-final.log
grep -n "FAIL" /tmp/unit-final.log | head -5 || echo "no FAILs"
echo "== delta footprint vs demo170 (nf-ship-ee1743) =="
diff -rq ~/nf-ship-ee1743/builds/demo170 . 2>/dev/null | grep -v "assets/" | head -20
echo "== build3.py / page3.html identical =="
cmp ~/nf-ship-ee1743/builds/demo170/build3.py build3.py && echo "build3.py identical"
cmp ~/nf-ship-ee1743/builds/demo170/page3.html page3.html && echo "page3.html identical"
cmp ~/nf-ship-ee1743/builds/demo170/game3.js game3.js && echo "game3.js identical"
echo "== hashes =="
sha256sum index.html world.js test3.mjs _built_module3.mjs lite.html
echo "== demo170 untouched =="
sha256sum ~/nf-ship-ee1743/builds/demo170/index.html ~/nf-ship-ee1743/builds/demo170/world.js ~/nf-ship-ee1743/builds/demo170/test3.mjs
echo "== exo still =="
git -C ~/nf-repo rev-parse origin/exo; git -C ~/nf-repo ls-remote origin exo
git -C ~/nf-build-ee1747 status --porcelain | head
git -C ~/nf-build-ee1747 rev-parse HEAD
