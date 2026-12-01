#!/bin/bash
set +e
echo "=== CONSUMER EE1600 LAND COMMIT+PUSH START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1600 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo126 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo126=$(git diff --cached --name-only | grep -v '^builds/demo126/' | wc -l)"
git diff --cached --name-only | grep -E 'game3|world|economy|test3' | head -10
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo126: consumer EE1600 land F-GAME-90 slice 1 THE WHISTLER from ee1589-whistler 2a6f191 (delta vs demo116@e80a801: world.js, game3.js, test3.mjs) + XS-2 THE MELT + THE SAND SKILL (F-GAME-78 + F-GAME-89) from ee1590-exosand-xs2 284c780 (delta vs demo117@d5d22ce: world.js, economy.js, game3.js, test3.mjs) - three-way merge-file per file, sequential WHISTLER then XS-2, all clean; base tree demo124@6e27118" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- ff nf-repo ---"
cd ~/nf-repo && git fetch origin exo 2>&1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; git status --porcelain | head; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "consumer_wt_status=$(git -C ~/nf-consumer-ee1600 status --porcelain | wc -l)"
echo "=== LAND COMMIT+PUSH DONE ==="
