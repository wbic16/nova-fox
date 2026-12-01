#!/bin/bash
set +e
echo "=== CONSUMER REGATE EE1596 SHIP COMMIT+PUSH START ==="
SHIP_EE=$(cat /tmp/ship-ee1596-ee.txt); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-ship-ee$SHIP_EE || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo124 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo124=$(git diff --cached --name-only | grep -v '^builds/demo124/' | wc -l)"
git diff --cached --name-only | grep -v "assets/$SHIP_EE" | head -20
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo124: stamp NF_SHIP_EE:$SHIP_EE" 2>&1 | tail -3
echo "stamp_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- ff nf-repo ---"
cd ~/nf-repo && git fetch origin exo 2>&1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; git status --porcelain | head; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "ship_wt_status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "=== SHIP COMMIT+PUSH DONE ==="
