#!/bin/bash
set -x
cd ~/nf-build-ee1761/builds/demo173 || exit 9
node --check world.js; echo "check-world:$?"
node --check game3.js; echo "check-game:$?"
node --check test3.mjs; echo "check-test:$?"
python3 build3.py > /tmp/pb.txt 2>&1; echo "build:$?"
python3 build3.py --lite > /tmp/pl.txt 2>&1; echo "lite:$?"
node test3.mjs > /tmp/pu.txt 2>&1; echo "unit:$?"
grep -E 'passed,|failed' /tmp/pu.txt | tail -3
sha256sum index.html lite.html _built_module3.mjs world.js game3.js test3.mjs build3.py page3.html
stat -c '%s %n' index.html
grep -c 'NF_SHIP_EE:1757' index.html lite.html game3.js || true
grep -o 'NF_SHIP_EE:[0-9]*' index.html | head -2
cmp build3.py ../demo172/build3.py && echo "build3-identical"
cmp page3.html ../demo172/page3.html && echo "page3-identical"
diff -rq --exclude=assets ../demo172 . 2>/dev/null | head -30
cd ~/nf-build-ee1761 || exit 9
git status --porcelain | head -20
sha256sum ~/nf-ship-ee1757/builds/demo172/index.html ~/nf-ship-ee1757/builds/demo172/world.js
git rev-parse origin/exo; git ls-remote origin exo
