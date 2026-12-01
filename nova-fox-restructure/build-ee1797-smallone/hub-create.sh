#!/bin/bash
set -ex
cd ~/nf-repo
git worktree add -b ee1797-smallone ~/nf-build-ee1797 e3e9c39227dff607d647d8ead59eddb3ef031f08 2>&1 | tail -3
cd ~/nf-build-ee1797
bash ~/nf-ship-ee1779/copy-tree.sh builds/demo178 builds/demo179 2>&1 | tail -3
echo "=== post-copy hashes demo179 (must equal demo178 stamp hashes) ==="
sha256sum builds/demo179/index.html builds/demo179/lite.html builds/demo179/world.js builds/demo179/game3.js builds/demo179/test3.mjs builds/demo179/build3.py builds/demo179/page3.html
grep -c 'NF_SHIP_EE:1792' builds/demo179/game3.js builds/demo179/index.html || true
cd builds/demo179
python3 build3.py 2>&1 | tail -3
python3 build3.py --lite 2>&1 | tail -3
echo "=== pristine unit baseline ==="
node test3.mjs 2>&1 | tail -2
