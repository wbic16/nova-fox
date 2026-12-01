#!/bin/bash
set +e
echo "=== CONSUMER EE1645 LAND COMMIT (local only, push after gates) ==="
cd ~/nf-consumer-ee1645 || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo148 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo148=$(git diff --cached --name-only | grep -vc '^builds/demo148/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo148: consumer EE1645 land F-GAME-52 Portal Slice 1 + F-GAME-98 license-key dialog (stacked: F52 delta demo141@a55d61d->demo142@8e8212c, then F98 delta demo145@b32bf55->demo146@1b6b167; three-way merge-file per file, all clean; landed sources byte-identical to demo146) + demo147 door-harness fix cdp_test3.mjs (ee1645-door-harness-fix a954935) onto fresh exo c443d5c; base tree demo142@c443d5c" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
echo "status_after=$(git status --porcelain | wc -l)"
echo "lsremote_consumer_branch=$(git ls-remote origin consumer-ee1645)"
echo "=== LAND COMMIT DONE (NOT pushed - gates decide) ==="
