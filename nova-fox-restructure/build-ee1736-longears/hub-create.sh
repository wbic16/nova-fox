#!/bin/bash
set -eu
EXO=5c3baaac84bbd869dff27b20bd44b2e0b9c69062
WT=~/nf-build-ee1736
[ ! -e "$WT" ] || { echo "WT EXISTS ABORT"; exit 1; }
git -C ~/nf-repo worktree add "$WT" -b ee1736-longears "$EXO"
git -C "$WT" rev-parse HEAD
cd "$WT"
bash ~/nf-ship-ee1734/copy-tree.sh builds/demo168 builds/demo169
ls builds/demo169/assets/
sha256sum builds/demo169/index.html builds/demo169/game3.js builds/demo169/world.js builds/demo169/test3.mjs builds/demo169/build3.py builds/demo169/page3.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo169/index.html | sort | uniq -c
git -C "$WT" status --porcelain | head
echo "== compare demo168 ship vs demo169 =="
diff -rq ~/nf-ship-ee1734/builds/demo168 builds/demo169 2>/dev/null | grep -v "assets/" | head -20 || true
