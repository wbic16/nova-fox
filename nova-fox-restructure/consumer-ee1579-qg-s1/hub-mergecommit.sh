#!/bin/bash
set +e
echo "=== CONSUMER EE1579 MERGE COMMIT+PUSH START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1579 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo114 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo114=$(git diff --cached --name-only | grep -v '^builds/demo114/' | wc -l)"
git diff --cached --name-only | grep -E 'questgivers|game3|world|build3|test3' | head -10
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo114: consumer EE1579 land Quest Givers S1 (F-GAME-84, system + Seren) from ee1576-qg-s1-seren 30de59d onto exo 33aeda0 - three-way merge-file per file, 0 conflicts; questgivers.js new" 2>&1 | tail -3
echo "merge_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- ff nf-repo ---"
cd ~/nf-repo && git fetch origin exo 2>&1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; git status --porcelain | head; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "consumer_wt_status=$(git -C ~/nf-consumer-ee1579 status --porcelain | wc -l)"
echo "=== MERGE COMMIT+PUSH DONE ==="
