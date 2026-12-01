#!/bin/bash
set +e
echo "=== CONSUMER EE1633 LAND COMMIT (LOCAL ONLY - push deferred until gates pass) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1633 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add .gitignore copy-tree.sh cadence/GATE-RULES.md builds/demo143 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_snapshot_paths=$(git diff --cached --name-only | grep -cE 'assets/[0-9]+/')"
echo "staged_outside_scope=$(git diff --cached --name-only | grep -v '^builds/demo143/' | grep -vE '^(\.gitignore|copy-tree\.sh|cadence/GATE-RULES\.md)$' | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo143/' | head -10
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo143: consumer EE1633 land F-GAME-52 Portal Slice 1 'Arrival tells the truth' from ee1632-fgame52-rebase 8e8212c (delta vs demo141@a55d61d: world.js, game3.js, test3.mjs - three-way merge-file per file, CLEAN, producer had resolved the EOF anchor onto demo141) + git snapshot discipline from ee1631-git-snapshot-discipline 9ed5ac1 (repo-root .gitignore NEW builds/*/assets/[0-9]*/, copy-tree.sh NEW, cadence/GATE-RULES.md rule 6, build3.py _snapshot_git_guard ported verbatim into demo143 - landed atomically with the root .gitignore; demo143 created from demo141 via copy-tree.sh, 32 snapshot dirs left behind, snapshot paths excluded per GATE-RULES rule 6) - F-GAME-98 license-key dialog REBASE-NEEDED test3.mjs (EOF summary anchor vs the stacked blocks incl. the newly landed F52 portal block; game3.js merged clean but feature rolled back whole, never hand-resolved); base tree demo141@a55d61d, exo head a55d61d" 2>&1 | tail -3
echo "land_commit=$(git rev-parse HEAD)"
echo "origin_exo_now=$(git ls-remote origin exo)"
echo "consumer_wt_status=$(git status --porcelain | wc -l)"
git status --porcelain | head -5
echo "=== LAND COMMIT DONE (NOT PUSHED) ==="
