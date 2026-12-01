#!/bin/bash
set +e
echo "=== RECON EE1386 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | head -5
echo "local_HEAD=$(git rev-parse HEAD)"
echo "local_HEAD_short=$(git rev-parse --short HEAD)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "origin_exo=$(git rev-parse origin/exo 2>/dev/null)"
echo "branch=$(git branch --show-current)"
echo "status:"; git status --porcelain | head -20
echo "log_oneline_5:"; git log --oneline -5
echo "--- demo77 harness ---"
sha256sum builds/demo77/cdp_test3.mjs
echo "ladderBase grep:"; grep -n "ladderBase" builds/demo77/cdp_test3.mjs; echo "grep_exit=$?"
echo "--- ladder section 1180,1235 ---"
sed -n '1180,1235p' builds/demo77/cdp_test3.mjs
echo "--- all credits assertions in file ---"
grep -n "credits" builds/demo77/cdp_test3.mjs | head -40
echo "--- worktrees ---"; git worktree list
echo "nf-ladderfix exists?"; ls -d ~/nf-ladderfix 2>/dev/null || echo "no"
echo "builds list:"; ls builds/
echo "=== RECON DONE ==="
