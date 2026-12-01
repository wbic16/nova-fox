#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git fetch origin exo 2>&1 | tail -3
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "dirty_tracked=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -20
echo "demo92_exists:"; ls -d builds/demo92 2>&1
echo "worktrees:"; git worktree list
ls -d ~/nf-* 2>/dev/null
echo "builds_tail:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -8
echo "demo91_index:"; sha256sum builds/demo91/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo91/index.html | sort | uniq -c; ls -l builds/demo91/index.html
