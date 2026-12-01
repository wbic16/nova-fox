#!/bin/bash
set +e
echo "=== CONSUMER EE1356 PHASE1 START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- REBASE-NEEDED check ---"
echo "log_tail_grep:"
grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | head
# hub home md
find ~ -maxdepth 2 -name "*.md" -exec grep -l "REBASE-NEEDED" {} \; 2>/dev/null | head -20
echo "grep_nf_repo_all:"
grep -r "REBASE-NEEDED" ~/nf-repo --include="*.md" 2>/dev/null | head -20; echo "grep_exit=$?"
# worktrees list
git -C ~/nf-repo worktree list 2>&1
for wt in ~/nf-f12 ~/nf-flight ~/nf-portal ~/nf-portraits ~/nf-encounter ~/nf-xsurfaces ~/nf-consumer-ee1352; do if [ -d "$wt" ]; then echo "WT $wt:"; grep -r "REBASE-NEEDED" "$wt" --include="*.md" 2>/dev/null | head -5; fi; done
echo "REBASE_CHECK_DONE"
echo "--- nf-repo before ---"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
echo "branch=$(git branch --show-current)"
git status --porcelain | head -100; echo "status_count=$(git status --porcelain | wc -l)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
git log --oneline HEAD..origin/exo 2>&1 | head -30
echo "--- fast-forward attempt (only if clean tracked? report) ---"
# Check dirty tracked vs untracked
echo "dirty_tracked=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | grep -v '^??' | head -20
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then
  git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"
else
  echo "STOP_DIRTY_TRACKED"
fi
echo "head_after=$(git rev-parse HEAD)"
git status --porcelain | head -100; echo "status_count_after=$(git status --porcelain | wc -l)"
echo "--- harness check ---"
grep -c "window stands open" builds/demo73/cdp_test3.mjs; echo "grep_window_exit=$?"
grep -n "window stands open" builds/demo73/cdp_test3.mjs | head -20
echo "--- unit gate ---"
cd ~/nf-repo/builds/demo73 || exit 1
node test3.mjs > /tmp/unit-ee1356.log 2>&1; echo "unit_exit=$?"
tail -20 /tmp/unit-ee1356.log
grep -E "passed|failed" /tmp/unit-ee1356.log | tail -5
echo "=== PHASE1 DONE ==="
