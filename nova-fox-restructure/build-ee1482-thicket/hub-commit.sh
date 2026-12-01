#!/bin/bash
set +e
cd ~/nf-repo || exit 9
grep -i "narrat\|beat\|intro film\|NOT EMBEDDED\|film" builds/demo94/build-lite.log | head -10
echo "--- status outside demo94:"
git status --porcelain | grep -v "builds/demo94" | head
git add builds/demo94
echo "staged_outside=$(git diff --cached --name-only | grep -vc '^builds/demo94/')"
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git commit -m "demo94: THE THICKET (monster stream) — build, unit 1683/0" 2>&1 | tail -3
echo "commit_exit=$?"
git rev-parse HEAD
git push origin exo 2>&1 | tail -3
echo "push_exit=$?"
git fetch origin exo 2>&1 | tail -1
echo "HEAD=$(git rev-parse HEAD)"; echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "dirty_tracked=$(git status --porcelain --untracked-files=no | wc -l)"
cd builds/demo94 && node test3.mjs 2>&1 | tail -1
