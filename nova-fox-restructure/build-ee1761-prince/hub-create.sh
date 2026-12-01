#!/bin/bash
set -ex
cd ~/nf-repo
git worktree add -b ee1761-prince-mesa-redesign ~/nf-build-ee1761 bba1e5648515553d92170dc7d25e570f029c284a 2>&1 | tail -5
cd ~/nf-build-ee1761
bash ~/nf-ship-ee1757/copy-tree.sh builds/demo172 builds/demo173 2>&1 | tail -5 || bash ~/nf-build-ee1761/copy-tree.sh builds/demo172 builds/demo173 2>&1 | tail -5
# demo172 source is in ship worktree, not necessarily in this worktree - check
ls builds/
sha256sum builds/demo173/index.html builds/demo173/world.js builds/demo173/game3.js builds/demo173/test3.mjs builds/demo173/build3.py builds/demo173/page3.html 2>&1
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo173/index.html | head; grep -c 'NF_SHIP_EE:1757' builds/demo173/index.html || true
sha256sum ~/nf-ship-ee1757/builds/demo172/index.html ~/nf-ship-ee1757/builds/demo172/world.js ~/nf-ship-ee1757/builds/demo172/test3.mjs
cd ~/nf-build-ee1761/builds/demo173 && node test3.mjs 2>&1 | tail -3
