#!/bin/bash
set -u
cd ~/nf-repo
git fetch origin exo 2>&1
NEWHEAD=$(git rev-parse origin/exo)
echo "origin_exo=$NEWHEAD"
echo "=== demo43 diff 7faf5dd..origin/exo (must be empty) ==="
git diff --stat 7faf5dd6d38e1a661c3282a1d96eaffc8eccbd35 $NEWHEAD -- builds/demo43
echo "diff_lines=$(git diff 7faf5dd6d38e1a661c3282a1d96eaffc8eccbd35 $NEWHEAD -- builds/demo43 | wc -l)"
echo "=== untracked demo55 vs committed demo55 spot check ==="
for f in index.html game3.js world.js; do
  if [ -f builds/demo55/$f ]; then a=$(sha256sum builds/demo55/$f | cut -d' ' -f1); b=$(git show $NEWHEAD:builds/demo55/$f | sha256sum | cut -d' ' -f1); echo "demo55/$f worktree=$a committed=$b"; fi
done
# Temp worktree at origin head
rm -rf /tmp/item5-wt
git worktree add --detach /tmp/item5-wt $NEWHEAD 2>&1 | tail -n 2
cd /tmp/item5-wt || exit 9
echo "wt_head=$(git rev-parse HEAD)"
git apply /tmp/item5-demo43.patch; echo "apply_exit=$?"
echo "=== HASHES IN WT ==="
ok=1
for f in cdp_test3.mjs world.js game3.js test3.mjs _built_module3.mjs index.html; do sha256sum builds/demo43/$f; cmp builds/demo43/$f /tmp/item5-files/$f && echo "$f IDENTICAL" || ok=0; done
echo "all_identical=$ok"
git status --porcelain
echo "=== UNIT ==="
cd /tmp/item5-wt/builds/demo43 && node test3.mjs > /tmp/item5-unit-mr.log 2>&1; echo "unit_exit=$?"
tail -n 5 /tmp/item5-unit-mr.log
grep -c "NF_SHIP_EE:1081" /tmp/item5-wt/builds/demo43/index.html || true
grep -o "NF_SHIP_EE:[0-9]*" /tmp/item5-wt/builds/demo43/index.html | head
