#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git fetch origin 2>&1 | tail -3
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | cut -f1)"
echo "BRANCH=$(git rev-parse --abbrev-ref HEAD)"
echo "TRACKED_DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
echo "--- untracked ---"
git status --porcelain | grep '^??' | head -20
echo "--- REBASE-NEEDED in top-level md ---"
grep -l "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "--- worktrees ---"
git worktree list
echo "--- sibling nf dirs ---"
ls -d ~/nf-*/ 2>/dev/null
for d in ~/nf-*/builds; do [ -d "$d" ] && echo "$d:" && ls "$d"; done
echo "--- committed trees in ~/nf-repo/builds ---"
git ls-tree --name-only HEAD builds/ | tail -20
echo "--- all demo dirs on disk in ~/nf-repo/builds ---"
ls builds/ | tail -25
echo "--- demo126 index ---"
sha256sum builds/demo126/index.html; wc -c builds/demo126/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo126/index.html | sort | uniq -c
echo "--- recent branches ---"
git branch -a | tail -25
echo "--- recent log ---"
git log --oneline -8
