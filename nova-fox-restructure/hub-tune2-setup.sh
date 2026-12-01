#!/bin/bash
set -e
cd ~/nf-repo
git worktree add ~/nf-tune2 -b tune-movement-v2 ebd9b62 2>&1 | tail -2
cd ~/nf-tune2/builds/demo73
node test3.mjs 2>&1 | tail -3
sed -n '5654,5692p' game3.js
grep -n "cellOfBlock" world.js | head -3
sed -n '440,480p' ../../builds/demo73/test3.mjs 2>/dev/null || sed -n '440,480p' test3.mjs
