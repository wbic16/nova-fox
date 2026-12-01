#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== COMMIT EE1551 demo103 ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD_before=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
if [ "$(git rev-parse HEAD)" != "f3aaf6dd530ab4ba20d0cbd69ab45a40de526813" ]; then echo "ABORT unexpected HEAD at commit"; exit 4; fi
echo "tracked_dirty_before=$(git status --porcelain --untracked-files=no | wc -l)"
git add builds/demo103; echo "add_exit=$?"
echo "--- staged files summary ---"
git diff --cached --name-only | sed 's|/.*||' | sort | uniq -c
echo "staged_total=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo103=$(git diff --cached --name-only | grep -vc '^builds/demo103/')"
git commit -m "demo103: THE PILLAR — harness pin build (fox-vision single-evaluate pin, drop guard reset, glimpses fold; harness-only, game bytes identical to demo102)"; echo "commit_exit=$?"
echo "HEAD_after=$(git rev-parse HEAD)"
echo "parent=$(git rev-parse HEAD~1)"
git log --oneline -3
echo "--- commit files ---"
git show --stat --oneline HEAD | head -10
git diff --name-only HEAD~1..HEAD | sed 's|/.*||' | sort | uniq -c
echo "commit_files_total=$(git diff --name-only HEAD~1..HEAD | wc -l)"
echo "commit_files_outside_demo103=$(git diff --name-only HEAD~1..HEAD | grep -vc '^builds/demo103/')"
git push origin exo; echo "push_exit=$?"
echo "ls_remote:"; git ls-remote origin exo
echo "origin_exo_after=$(git rev-parse origin/exo)"
echo "tracked_dirty_after=$(git status --porcelain --untracked-files=no | wc -l)"
echo "--- demo103 index final ---"
sha256sum builds/demo103/index.html; wc -c builds/demo103/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo103/index.html | sort | uniq -c
sha256sum builds/demo103/cdp_test3.mjs
echo "=== DONE ==="
