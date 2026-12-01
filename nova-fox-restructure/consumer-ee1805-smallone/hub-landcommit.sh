#!/bin/bash
set +e
echo "=== CONSUMER EE1805 LAND COMMIT+PUSH ==="
cd ~/nf-consumer-ee1805 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo180 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo180=$(git diff --cached --name-only | grep -vc '^builds/demo180/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo180: THE SMALL ONE — new kind smallone (F-GAME-90 §4 item 4, monster stream)" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "wt_status=$(git status --porcelain | wc -l)"
echo "=== LAND COMMIT DONE ==="
