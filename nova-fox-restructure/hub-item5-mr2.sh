#!/bin/bash
set -eu
cd ~/nf-repo
mkdir -p /tmp/item5-files
# 1. Preserve demo43 delta as patch + file copies
git diff -- builds/demo43 > /tmp/item5-demo43.patch
wc -c /tmp/item5-demo43.patch
for f in cdp_test3.mjs world.js game3.js test3.mjs _built_module3.mjs index.html; do cp builds/demo43/$f /tmp/item5-files/$f; done
sha256sum /tmp/item5-files/* 
# also preserve demo21 dirty patch for safety record
git diff -- builds/demo21 > /tmp/demo21-preserve.patch; wc -c /tmp/demo21-preserve.patch
# 2. Revert demo43 worktree to HEAD version
git checkout -- builds/demo43
git status --porcelain -- builds/demo43; echo "demo43_clean_check_done"
# 3. Fast-forward to origin/exo; stash demo21 only if it blocks
if ! git merge --ff-only origin/exo 2>/tmp/ff-err.txt; then
  echo "FF failed, trying demo21 stash route:"; cat /tmp/ff-err.txt
  git stash push -- builds/demo21/cdp_test3.mjs
  git merge --ff-only origin/exo
  git stash pop
fi
echo "=== HEAD AFTER FF ==="; git rev-parse HEAD
# 4. Apply demo43 patch onto new head
git apply /tmp/item5-demo43.patch
echo "apply_exit=$?"
echo "=== HASHES AFTER APPLY ==="
for f in cdp_test3.mjs world.js game3.js test3.mjs _built_module3.mjs index.html; do sha256sum builds/demo43/$f; done
echo "=== COMPARE TO SAVED ==="
for f in cdp_test3.mjs world.js game3.js test3.mjs _built_module3.mjs index.html; do cmp builds/demo43/$f /tmp/item5-files/$f && echo "$f IDENTICAL"; done
echo "=== STATUS ==="; git status --porcelain
echo "=== DIFFSTAT ==="; git diff --stat -- builds/demo43
grep -o "NF_SHIP_EE:[0-9]*" builds/demo43/index.html | head
