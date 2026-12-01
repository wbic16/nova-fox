#!/bin/bash
set -u
cd ~/nf-gfix || { echo NO_NF_GFIX; exit 1; }
echo "wg8_tip=$(git rev-parse wg8-terrain 2>&1)"
echo "wg7_tip=$(git rev-parse wg7-color 2>&1)"
echo "exo_base_check=$(git rev-parse 1742cbf8d93eabe7936d46dffa64b42d45c6735c 2>&1)"
git branch --list 'wg*'
git worktree list | grep -E 'wg|gfix'
ls -d ~/nf-wg7 ~/nf-wg8 ~/nf-wg9 2>&1
if git show-ref --verify --quiet refs/heads/wg9-nature; then echo "WG9_BRANCH_EXISTS $(git rev-parse wg9-nature)"; git log --oneline wg8-terrain..wg9-nature 2>&1 | head -20; else echo "WG9_BRANCH_ABSENT"; fi
for wt in ~/nf-wg7 ~/nf-wg8 ~/nf-wg9; do if [ -d "$wt" ]; then echo "--- $wt status"; git -C "$wt" status --short 2>&1 | head -20; git -C "$wt" rev-parse HEAD 2>&1; fi; done
echo "--- grep wg9 in worktrees status/diff names"
grep -rn "wg9" ~/nf-wg7/builds/demo72/test3.mjs ~/nf-wg8/builds/demo72/test3.mjs 2>&1 | head
echo "--- REBASE-NEEDED search"
grep -rn "REBASE-NEEDED" ~/nf-gfix/*.md ~/nf-wg7/*.md ~/nf-wg8/*.md ~/*.md 2>/dev/null | head -20; echo "rebase_grep_done"
grep -c "REBASE-NEEDED" ~/nf-gfix/builds/demo72/*.md 2>/dev/null | head
echo "--- wg8 tree files"
ls ~/nf-wg8/builds/demo72/world.js ~/nf-wg8/builds/demo72/game3.js ~/nf-wg8/builds/demo72/test3.mjs
wc -l ~/nf-wg8/builds/demo72/world.js ~/nf-wg8/builds/demo72/game3.js ~/nf-wg8/builds/demo72/test3.mjs
echo "=== DONE ==="
