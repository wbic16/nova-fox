#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git add builds/demo82
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo82/' | head; echo "outside_demo82=$(git diff --cached --name-only | grep -vc '^builds/demo82/')"
git commit -m "demo82: crossHomeToNova per-attempt logging instrumentation (engine stream, EE 1418)"
echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git log --oneline -2
git push origin exo
echo "push_exit=$?"
echo "ls_remote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
