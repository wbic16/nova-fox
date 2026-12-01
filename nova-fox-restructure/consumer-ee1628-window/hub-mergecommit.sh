#!/bin/bash
set +e
echo "=== CONSUMER EE1628 LAND COMMIT (LOCAL ONLY - push deferred until gates pass) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1628 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo141 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo141=$(git diff --cached --name-only | grep -v '^builds/demo141/' | wc -l)"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo141: consumer EE1628 land F-GAME-93 F1 aggro diagnostic from ee1622-fgame93-rebase 553786b (delta vs demo135@4cb8b3a: game3.js, page3.html, test3.mjs) + F-GAME-94 HP bars from ee1624-fgame94-rebase 8ce1551 (delta vs demo136: world.js, game3.js, page3.html, test3.mjs) + F-GAME-96 recoil + per-hit aggression from ee1626-fgame96-rebase 531f79a (delta vs demo137: world.js, test3.mjs) + F-GAME-97 threat presentation from ee1627-fgame97-rebase c1edee1 (delta vs demo139: world.js, game3.js, test3.mjs) + Modularization Step 1 music.js extraction from ee1624-mod-music-core d29ac63 (delta vs demo135@4cb8b3a: music.js NEW, game3.js, build3.py, test3.mjs) - three-way merge-file per file, queue order F93 F94 F96 F97 F52 MOD, F93+F94+F96+F97+MOD clean; F-GAME-52 portal Slice 1 REBASE-NEEDED test3.mjs (EOF anchor collision with the stacked test blocks, rolled back whole); base tree demo135@4cb8b3a, exo head 8bf735e (cadence commit, no game tree touched)" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
echo "origin_exo_now=$(git ls-remote origin exo)"
echo "consumer_wt_status=$(git status --porcelain | wc -l)"
echo "=== LAND COMMIT DONE (NOT PUSHED) ==="
