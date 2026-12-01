#!/bin/bash
set -eu
EXO=bc23c7f4084f6b8337b18ef0a492a20492f23f92
WT=~/nf-build-ee1747
[ ! -e "$WT" ] || { echo "WT EXISTS ABORT"; exit 1; }
git -C ~/nf-repo worktree add "$WT" -b ee1747-fgame114-guardian-wall "$EXO"
git -C "$WT" rev-parse HEAD
cd "$WT"
ls ~/nf-ship-ee1743/copy-tree.sh
bash ~/nf-ship-ee1743/copy-tree.sh builds/demo170 builds/demo171
ls builds/demo171/assets/ 2>/dev/null | head
sha256sum builds/demo171/index.html builds/demo171/world.js builds/demo171/test3.mjs builds/demo171/build3.py builds/demo171/page3.html builds/demo171/game3.js
grep -o "NF_SHIP_EE:[0-9]*" builds/demo171/index.html | sort | uniq -c
diff -rq ~/nf-ship-ee1743/builds/demo170 builds/demo171 2>/dev/null | grep -v "assets/" | head -20 || true
git -C "$WT" status --porcelain | head
