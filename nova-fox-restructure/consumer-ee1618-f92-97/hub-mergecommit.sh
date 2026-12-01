#!/bin/bash
set +e
echo "=== CONSUMER EE1618 LAND COMMIT (LOCAL ONLY - push deferred until gates pass per brief) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1618 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo135 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo135=$(git diff --cached --name-only | grep -v '^builds/demo135/' | wc -l)"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo135: consumer EE1618 land F-GAME-92 hum bound (rebased) from ee1617-hum-bound-rebase bef2770 (delta vs demo131@e63b21e: world.js, game3.js, test3.mjs) + F-GAME-95 strike-applied animation from ee1610-strike-anim 3cd960f (delta vs demo126@e0d4a67: world.js, game3.js, test3.mjs) - three-way merge-file per file, queue order F92 F93 F94 F95 F96 F97, F92+F95 clean; F-GAME-93 REBASE-NEEDED test3.mjs, F-GAME-94 REBASE-NEEDED world.js+test3.mjs, F-GAME-96 REBASE-NEEDED world.js+test3.mjs, F-GAME-97 REBASE-NEEDED game3.js (all rolled back whole); base tree demo131@e63b21e" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
echo "origin_exo_now=$(git ls-remote origin exo)"
echo "consumer_wt_status=$(git status --porcelain | wc -l)"
echo "=== LAND COMMIT DONE (NOT PUSHED) ==="
