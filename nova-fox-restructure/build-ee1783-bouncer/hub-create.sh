#!/bin/bash
set -ex
cd ~/nf-repo
git worktree add -b ee1783-bouncer ~/nf-build-ee1783 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c 2>&1 | tail -3
cd ~/nf-build-ee1783
bash ~/nf-ship-ee1779/copy-tree.sh builds/demo176 builds/demo177 2>&1 | tail -3
sha256sum builds/demo177/index.html builds/demo177/world.js builds/demo177/game3.js builds/demo177/test3.mjs builds/demo177/build3.py builds/demo177/page3.html
grep -c 'NF_SHIP_EE:1779' builds/demo177/game3.js builds/demo177/index.html || true
cd builds/demo177
python3 build3.py 2>&1 | tail -3
python3 build3.py --lite 2>&1 | tail -3
node test3.mjs 2>&1 | tail -2
