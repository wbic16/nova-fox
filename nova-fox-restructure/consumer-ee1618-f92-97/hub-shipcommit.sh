#!/bin/bash
set +e
echo "=== CONSUMER EE1618 SHIP COMMIT+PUSH START ==="
SHIP_EE=$(cat /tmp/ship-ee1618-ee.txt); echo "SHIP_EE=$SHIP_EE"
cd ~/nf-ship-ee$SHIP_EE || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo135 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo135=$(git diff --cached --name-only | grep -v '^builds/demo135/' | wc -l)"
git diff --cached --name-only | grep -v "assets/$SHIP_EE" | head -20
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo135: stamp NF_SHIP_EE:$SHIP_EE" 2>&1 | tail -3
echo "stamp_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "ship_wt_status=$(git -C ~/nf-ship-ee$SHIP_EE status --porcelain | wc -l)"
echo "NOTE: nf-repo ff intentionally skipped - its checked-out branch is the F-GAME-96 producer branch (ee1613-recoil-aggression @ b3de164), not to be disturbed"
echo "=== SHIP COMMIT+PUSH DONE ==="
