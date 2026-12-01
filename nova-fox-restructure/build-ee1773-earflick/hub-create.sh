#!/bin/bash
set -ex
cd ~/nf-repo
git worktree add -b ee1773-earflick ~/nf-build-ee1773 07369836a7a2ccac2c01de9a1aa102662d1c3018 2>&1 | tail -5
cd ~/nf-build-ee1773
bash ~/nf-ship-ee1768/copy-tree.sh builds/demo174 builds/demo175 2>&1 | tail -5
ls builds/
sha256sum builds/demo175/index.html builds/demo175/world.js builds/demo175/game3.js builds/demo175/test3.mjs builds/demo175/build3.py builds/demo175/page3.html
sha256sum ~/nf-ship-ee1768/builds/demo174/index.html ~/nf-ship-ee1768/builds/demo174/game3.js ~/nf-ship-ee1768/builds/demo174/test3.mjs
grep -c 'NF_SHIP_EE:1768' builds/demo175/game3.js builds/demo175/index.html builds/demo175/lite.html
cd builds/demo175 && node test3.mjs 2>&1 | tail -3
