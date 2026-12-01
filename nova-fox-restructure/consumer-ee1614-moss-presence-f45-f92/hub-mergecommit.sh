#!/bin/bash
set +e
echo "=== CONSUMER EE1614 LAND COMMIT+PUSH START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1614 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo131 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo131=$(git diff --cached --name-only | grep -v '^builds/demo131/' | wc -l)"
git diff --cached --name-only | grep -E 'game3|world|identity|test3' | head -10
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo131: consumer EE1614 land THE MOSS from ee1608-moss 58215d2 (delta vs demo126@e0d4a67: world.js, game3.js, test3.mjs) + ExoSand PRESENCE FIX F-GAME-77/78 from ee1609-exosand-presence 9db9612 (delta vs demo126@e0d4a67: world.js, game3.js, test3.mjs) + F-GAME-45 account fix from ee1611-fgame45-account 9240f06 (delta vs demo126@e0d4a67: identity.js, game3.js, test3.mjs) - three-way merge-file per file, sequential MOSS then PRESENCE then F45, all clean; F-GAME-92 hum bound (ee1611-hum-bound 55480d0) NOT landed: REBASE-NEEDED, test3.mjs import-line conflict vs PRESENCE delta; base tree demo126@e0d4a67" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- ff nf-repo ---"
cd ~/nf-repo && git fetch origin exo 2>&1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; git status --porcelain | head; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "consumer_wt_status=$(git -C ~/nf-consumer-ee1614 status --porcelain | wc -l)"
echo "=== LAND COMMIT+PUSH DONE ==="
