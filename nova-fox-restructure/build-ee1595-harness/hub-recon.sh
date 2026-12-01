#!/bin/bash
set +e
echo "=== PRODUCER HARNESS EE1595 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=3f396ea1862615beb0f24f82f411e009e8d45131"
echo "HEAD_MATCH: $([ "$(git rev-parse HEAD)" = "3f396ea1862615beb0f24f82f411e009e8d45131" ] && echo YES || echo NO)"
git log --oneline -3
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- demo120 stamp ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo120/index.html | sort | uniq -c
echo "demo120_present: $([ -d builds/demo120 ] && echo YES || echo NO)"
echo "--- FULL SCAN demo numbers ---"
echo "worktrees:"
git worktree list
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do echo "WT $wt:"; ls "$wt/builds" 2>/dev/null | grep -E '^demo[0-9]+$' | sort -V; done
echo "builds_in_nf_repo:"
ls builds | grep -E '^demo[0-9]+$' | sort -V
echo "remote_branches:"
git ls-remote origin | head -100
echo "branches_local:"
git branch -a | head -100
echo "exo_head_builds:"
git ls-tree --name-only origin/exo builds/ | grep -E 'demo' | sort -V
echo "--- cdp_test3 failing check in demo120 ---"
grep -n "clean UI: quest, score and sync" builds/demo120/cdp_test3.mjs
grep -n "scoreline\|questline\|syncline" builds/demo120/cdp_test3.mjs | head -60
echo "=== RECON DONE ==="
