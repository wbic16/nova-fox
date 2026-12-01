#!/bin/bash
set +e
echo "=== CONSUMER EE1651 LAND COMMIT (local only, push after gates) ==="
cd ~/nf-consumer-ee1651 || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo153 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo153=$(git diff --cached --name-only | grep -vc '^builds/demo153/')"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -c 'assets/[0-9]')"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo153: consumer EE1651 land F-GAME-105 dance emote (delta demo141@a55d61d->demo144@746913f from nova-fox-archive ee1637-dance-emote; three-way merge-file game3.js+test3.mjs, all clean) onto fresh exo 50a1987; base tree demo148@50a1987 (demo149-152 occupied by other worktrees, demo153 next free)" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
echo "status_after=$(git status --porcelain | wc -l)"
echo "=== LAND COMMIT DONE (NOT pushed - gates decide) ==="
