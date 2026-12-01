#!/bin/bash
set -e
cd ~/nf-repo
git fetch origin 2>&1 | tail -2
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
test ! -e ~/nf-presence-ee1609 || { echo WORKTREE_EXISTS; exit 9; }
git branch --list ee1609-exosand-presence | grep . && { echo BRANCH_EXISTS; exit 9; } || true
git worktree add ~/nf-presence-ee1609 -b ee1609-exosand-presence origin/exo 2>&1 | tail -3
cd ~/nf-presence-ee1609
echo "WT_HEAD=$(git rev-parse HEAD)"
test ! -e builds/demo127 || { echo DEMO127_EXISTS_IN_WT; exit 9; }
cp -a builds/demo126 builds/demo127
echo "=== baseline unit demo127 (pre-edit) ==="
(cd builds/demo127 && node test3.mjs > /tmp/base-presence.log 2>&1; echo "base_exit=$?")
tail -3 /tmp/base-presence.log
python3 /tmp/edit-presence.py ~/nf-presence-ee1609/builds/demo127
for f in world.js game3.js test3.mjs; do (cd builds/demo127 && node --check $f && echo "check_ok $f"); done
echo "=== rebuild ==="
(cd builds/demo127 && python3 build3.py > /tmp/build-presence.log 2>&1; echo "build_exit=$?")
tail -5 /tmp/build-presence.log
echo "=== final unit ==="
(cd builds/demo127 && node test3.mjs > /tmp/final-presence.log 2>&1; echo "final_exit=$?")
tail -3 /tmp/final-presence.log
grep -c "EE1609 pin" builds/demo127/test3.mjs || true
git status --porcelain | head -20
diff -rq builds/demo126 builds/demo127 || true
