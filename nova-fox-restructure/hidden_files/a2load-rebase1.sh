#!/bin/bash
cd ~/nf-a2-load || exit 1
echo "STATUS: $(git status --porcelain | wc -l) uncommitted changes"
git branch a2-load-pre-rebase-bc537c2 bc537c2 2>&1 || echo "backup branch exists or failed"
git reset --hard 880b023
git rebase a2-move > /tmp/a2load-rebase.log 2>&1
echo "REBASE EXIT: $?"
cat /tmp/a2load-rebase.log
echo "=== status ==="
git status --short
echo "=== conflicted files ==="
git diff --name-only --diff-filter=U
