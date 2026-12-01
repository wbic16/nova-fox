#!/bin/bash
set +e
echo "=== CONSUMER EE1563 MERGE COMMIT+PUSH START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
WT=~/nf-consumer-ee1563
cd "$WT" || exit 1
echo "head_before=$(git rev-parse HEAD)"
git add builds/demo108 audio/narration-audio-joy 2>&1; echo "add_exit=$?"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v 'builds/demo108' | head -10
git diff --cached --stat | tail -3
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo108: consumer merge EE1563 — F-GAME-87 hum cue (ebe0ef4) delta on demo107 head 5636c50; unit 1938/0" 2>&1 | tail -3
echo "merge_commit=$(git rev-parse HEAD)"
git fetch origin exo 2>&1 | tail -1
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
cd ~/nf-repo && git fetch origin exo 2>&1 | tail -1
if [ "$(git status --porcelain | grep -v '^??' | wc -l)" = "0" ]; then git merge --ff-only origin/exo 2>&1; echo "ff_exit=$?"; else echo "NF_REPO_DIRTY_SKIP_FF"; fi
echo "nf_repo_head=$(git rev-parse HEAD)"
echo "=== MERGE COMMIT+PUSH DONE ==="
