#!/bin/bash
set -u
cd ~/nf-repo
echo "=== HEAD ==="; git rev-parse HEAD
echo "=== STASH LIST ==="; git stash list
echo "=== STATUS BEFORE RESTORE ==="; git status --porcelain | head -n 20
# Restore demo21 from stash if present
if git stash list | grep -q .; then git stash pop; echo "stash_pop_exit=$?"; fi
# Restore demo43 delta
git apply /tmp/item5-demo43.patch; echo "apply_exit=$?"
echo "=== STATUS AFTER RESTORE ==="; git status --porcelain | head -n 30
echo "=== DEMO43 HASHES ==="
for f in cdp_test3.mjs world.js game3.js test3.mjs _built_module3.mjs index.html; do sha256sum builds/demo43/$f; cmp builds/demo43/$f /tmp/item5-files/$f && echo "$f MATCHES-SAVED"; done
echo "=== DEMO21 DIFFSTAT ==="; git diff --stat -- builds/demo21
echo "=== DEMO55 UNTRACKED CHECK ==="; git status --porcelain -- builds/demo55 | head -n 3; git status --porcelain -- builds/demo55 | wc -l
