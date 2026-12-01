#!/bin/bash
set +e
echo "=== CONSUMER EE1638 LAND COMMIT (local only) ==="
cd ~/nf-consumer-ee1638 || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo145 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo145=$(git diff --cached --name-only | grep -vc '^builds/demo145/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git diff --cached --name-only | grep -v 'assets/' | head -20
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo145: consumer EE1638 land F-GAME-52 Portal Slice 1 from ee1632-fgame52-rebase 8e8212c (delta vs demo141@a55d61d: world.js, game3.js, test3.mjs) onto fresh exo c443d5c - three-way merge-file per file, all clean; F-GAME-98 REBASE-NEEDED test3.mjs (EOF anchor: its demo144 delta is stacked on the F52 portal block the fresh tree lacks), rolled back whole; base tree demo142@c443d5c (fresh-repo import of EE1630 head); unit 2296/0" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
echo "status_after=$(git status --porcelain | wc -l)"
echo "lsremote_consumer_branch=$(git ls-remote origin consumer-ee1638)"
echo "=== LAND COMMIT DONE (NOT pushed - gates decide) ==="
