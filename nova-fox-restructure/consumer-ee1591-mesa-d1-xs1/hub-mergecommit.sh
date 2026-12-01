#!/bin/bash
set +e
echo "=== CONSUMER EE1591 MERGE COMMIT+PUSH START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1591 || exit 1
echo "head_before=$(git rev-parse HEAD) branch=$(git branch --show-current)"
git add builds/demo120 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
echo "staged_outside_demo120=$(git diff --cached --name-only | grep -v '^builds/demo120/' | wc -l)"
git diff --cached --name-only | grep -E 'game3|world|page3|test3' | head -10
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo120: consumer EE1591 land MESA (at head e80a801) + F-GAME-88 D1 from ee1586-dopamine-d1 e782c3c + F-GAME-77 XS-1 from ee1588-exosand-xs1 d5d22ce - three-way merge-file per file, sequential D1 then XS1" 2>&1 | tail -3
echo "merge_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- ff nf-repo ---"
cd ~/nf-repo && git fetch origin exo 2>&1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; git status --porcelain | head; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "consumer_wt_status=$(git -C ~/nf-consumer-ee1591 status --porcelain | wc -l)"
echo "=== MERGE COMMIT+PUSH DONE ==="
