#!/bin/bash
set -x
cd ~/nf-repo || exit 9
git fetch origin 2>&1 | tail -5
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE_EXO=$(git ls-remote origin exo)"
echo "EXPECTED=07369836a7a2ccac2c01de9a1aa102662d1c3018"
grep -c REBASE-NEEDED ~/nf-repo/*.md 2>/dev/null || true
echo "REBASE_TOTAL=$(grep -h REBASE-NEEDED ~/nf-repo/*.md 2>/dev/null | wc -l)"
find ~ -maxdepth 4 -type d -name demo175 2>/dev/null | head -20; echo DEMO175_FIND_DONE
ls -d ~/nf-build-ee1773 2>/dev/null || echo worktree-free
git branch --list 'ee1773*'; git ls-remote origin 'ee1773*' || true
git worktree list
ls ~/nf-ship-ee1768/copy-tree.sh ~/nf-ship-*/copy-tree.sh 2>/dev/null
ls -d ~/nf-ship-ee1768/builds/demo174 2>/dev/null
sha256sum ~/nf-ship-ee1768/builds/demo174/index.html ~/nf-ship-ee1768/builds/demo174/game3.js ~/nf-ship-ee1768/builds/demo174/world.js ~/nf-ship-ee1768/builds/demo174/test3.mjs ~/nf-ship-ee1768/builds/demo174/build3.py ~/nf-ship-ee1768/builds/demo174/page3.html 2>&1
grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-ship-ee1768/builds/demo174/game3.js | head
grep -c 'NF_SHIP_EE:1768' ~/nf-ship-ee1768/builds/demo174/game3.js ~/nf-ship-ee1768/builds/demo174/index.html ~/nf-ship-ee1768/builds/demo174/lite.html 2>&1
cd ~/nf-ship-ee1768/builds/demo174 && node test3.mjs 2>&1 | tail -3
