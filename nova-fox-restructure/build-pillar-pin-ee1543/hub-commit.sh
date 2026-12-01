#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== COMMIT EE1543 demo101 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD_before=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "tracked_dirty_before=$(git status --porcelain --untracked-files=no | wc -l)"
git add builds/demo101; echo "add_exit=$?"
echo "--- staged files summary ---"
git diff --cached --name-only | sed 's|/.*||' | sort | uniq -c
echo "staged_total=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo101=$(git diff --cached --name-only | grep -vc '^builds/demo101/')"
git commit -m "demo101: THE PILLAR — menu-gate harness pin/instrumentation build (harness-only, game bytes identical to demo100)"; echo "commit_exit=$?"
echo "HEAD_after=$(git rev-parse HEAD)"
git log --oneline -3
echo "--- commit files ---"
git show --stat --oneline HEAD | head -10
git diff --name-only HEAD~1..HEAD | sed 's|/.*||' | sort | uniq -c
echo "commit_files_total=$(git diff --name-only HEAD~1..HEAD | wc -l)"
echo "commit_files_outside_demo101=$(git diff --name-only HEAD~1..HEAD | grep -vc '^builds/demo101/')"
git push origin exo; echo "push_exit=$?"
echo "ls_remote:"; git ls-remote origin exo
echo "origin_exo_after=$(git rev-parse origin/exo)"
echo "tracked_dirty_after=$(git status --porcelain --untracked-files=no | wc -l)"
echo "--- demo101 index final ---"
sha256sum builds/demo101/index.html; wc -c builds/demo101/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo101/index.html | sort | uniq -c
echo "=== DONE ==="
