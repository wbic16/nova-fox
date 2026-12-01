#!/bin/bash
set -eu
EXO=9df44ecd720a8c34889b5d2a40f099b89de9aa13
WT=~/nf-build-ee1710
[ ! -e "$WT" ] || { echo "WT EXISTS ABORT"; exit 1; }
git -C ~/nf-repo worktree add "$WT" -b ee1710-honeybear "$EXO"
git -C "$WT" rev-parse HEAD
cd "$WT"
bash ~/nf-ship-ee1705/copy-tree.sh builds/demo162 builds/demo163
ls builds/demo163/assets/
sha256sum builds/demo163/index.html builds/demo163/game3.js builds/demo163/world.js builds/demo163/test3.mjs builds/demo163/build3.py builds/demo163/page3.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo163/index.html | sort | uniq -c
git -C "$WT" status --porcelain | head
echo "== compare demo162 vs demo163 =="
diff -rq ~/nf-ship-ee1705/builds/demo162 builds/demo163 2>/dev/null | grep -v "assets/" | head -20 || true
