#!/bin/bash
set -eu
EXO=7a64ec35f50cedcd3a82d8d19df133babc748cfa
WT=~/nf-build-ee1690
[ ! -e "$WT" ] || { echo "WT EXISTS ABORT"; exit 1; }
git -C ~/nf-repo worktree add "$WT" -b ee1690-captain "$EXO"
git -C "$WT" rev-parse HEAD
cd "$WT"
bash ~/nf-ship-ee1685/copy-tree.sh builds/demo158 builds/demo159
ls builds/demo159/assets/
sha256sum builds/demo159/index.html builds/demo159/game3.js builds/demo159/world.js builds/demo159/test3.mjs builds/demo159/build3.py builds/demo159/page3.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo159/index.html | sort | uniq -c
git -C "$WT" status --porcelain | head
