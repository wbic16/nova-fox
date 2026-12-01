#!/bin/bash
set -eu
EXO=a3457289e092ec2af9f1935e0d7ea0e0c58fe026
WT=~/nf-build-ee1721
[ ! -e "$WT" ] || { echo "WT EXISTS ABORT"; exit 1; }
git -C ~/nf-repo worktree add "$WT" -b ee1721-fgame120 "$EXO"
git -C "$WT" rev-parse HEAD
cd "$WT"
bash ~/nf-ship-ee1717/copy-tree.sh builds/demo164 builds/demo165
echo "== post-copy hashes demo165 =="
sha256sum builds/demo165/index.html builds/demo165/lite.html builds/demo165/game3.js builds/demo165/world.js builds/demo165/test3.mjs builds/demo165/build3.py builds/demo165/page3.html builds/demo165/_built_module3.mjs
echo "== demo164 hashes =="
sha256sum ~/nf-ship-ee1717/builds/demo164/index.html ~/nf-ship-ee1717/builds/demo164/game3.js ~/nf-ship-ee1717/builds/demo164/world.js ~/nf-ship-ee1717/builds/demo164/test3.mjs
echo "== diff demo164 vs demo165 (excl assets snapshot) =="
diff -rq ~/nf-ship-ee1717/builds/demo164 builds/demo165 2>/dev/null | grep -v "assets/" | head -20 || true
git -C "$WT" status --porcelain | head
grep -rn "standFeetY" builds/demo165/test3.mjs
