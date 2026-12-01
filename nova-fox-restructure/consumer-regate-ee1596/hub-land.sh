#!/bin/bash
set +e
echo "=== CONSUMER REGATE EE1596 LAND START (demo124 = demo120 + harness-only delta) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
HEAD=$(git rev-parse origin/exo); echo "exo_head=$HEAD"
[ "$HEAD" = "3f396ea1862615beb0f24f82f411e009e8d45131" ] || { echo "HEAD_MOVED_ABORT"; exit 1; }
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo124" ] && { echo "demo124 EXISTS in $wt"; FOUND=1; }; done
[ "$FOUND" = "0" ] && echo "demo124 FREE everywhere" || { echo "DEMO124_TAKEN_ABORT"; exit 1; }
WT=~/nf-consumer-ee1596
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1596 2>&1; fi
git worktree add -b consumer-ee1596 "$WT" origin/exo 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
cp -a builds/demo120 builds/demo124; echo "cp_exit=$?"
echo "demo124_files=$(find builds/demo124 -type f | wc -l)"
echo "--- apply ONLY harness delta: cdp_test3.mjs from demo123 @ 911f776 ---"
git show 911f7764c4675c6279d716eb967c4286abba2037:builds/demo123/cdp_test3.mjs > builds/demo124/cdp_test3.mjs; echo "show_exit=$?"
echo "demo124_cdp_sha=$(sha256sum builds/demo124/cdp_test3.mjs)"
echo "EXPECTED_CDP_SHA=ea1fa551581bb6a1b6ad9aba45c29c3c927e87a4f549bc3ac37bf556dbfcbb47"
echo "--- proof: diff -rq demo120 vs demo124 (expect ONLY cdp_test3.mjs) ---"
diff -rq builds/demo120 builds/demo124; echo "diff_exit=$?"
echo "--- game files byte-identical ---"
for f in game3.js page3.html world.js economy.js test3.mjs index.html lite.html _built_module3.mjs; do cmp -s builds/demo120/$f builds/demo124/$f && echo "$f IDENTICAL" || echo "$f DIFFERS"; done
node --check builds/demo124/cdp_test3.mjs 2>&1 && echo "node_check_cdp OK"
echo "new_check_count=$(grep -c 'clean UI: quest and score lines render by default, sync line is optional, off by default' builds/demo124/cdp_test3.mjs)"
echo "old_check_count=$(grep -c 'clean UI: quest, score and sync lines are optional, off by default' builds/demo124/cdp_test3.mjs)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo124/index.html | sort | uniq -c
echo "status_count=$(git status --porcelain | wc -l)"; git status --porcelain | head -5
echo "=== LAND DONE (no commit yet) ==="
