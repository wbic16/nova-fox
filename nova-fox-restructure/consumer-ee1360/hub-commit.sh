#!/bin/bash
set +e
echo "=== SHIP EE1361 COMMIT+PUSH START ==="
cd ~/nf-ship-ee1360 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git status --porcelain | head -10; echo "status_count=$(git status --porcelain | wc -l)"
git add builds/demo73 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v "assets/1361" 
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo73: stamp NF_SHIP_EE:1361" 2>&1 | tail -3; echo "commit_exit=${PIPESTATUS[0]}"
echo "stamp_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- ff nf-repo ---"
cd ~/nf-repo && git fetch origin exo 2>&1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "=== COMMIT+PUSH DONE ==="
