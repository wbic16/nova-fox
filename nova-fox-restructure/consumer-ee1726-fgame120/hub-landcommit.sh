#!/bin/bash
set +e
echo "=== CONSUMER EE1726 LAND COMMIT+PUSH ==="
cd ~/nf-consumer-ee1726 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo166 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo166=$(git diff --cached --name-only | grep -vc '^builds/demo166/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo166: a standing rift crosses from its own cell's ground (F-GAME-120)" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "wt_status=$(git status --porcelain | wc -l)"
echo "=== LAND COMMIT DONE ==="
