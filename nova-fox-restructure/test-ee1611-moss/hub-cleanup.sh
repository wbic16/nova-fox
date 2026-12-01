#!/bin/bash
set +e
echo "===CLEANUP untracked copy ~/nf-repo/builds/demo127==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
rm -rf ~/nf-repo/builds/demo127; echo "rm_exit=$?"
echo "demo127_after:"; ls -d ~/nf-repo/builds/demo127 2>&1
cd ~/nf-repo || exit 9
echo "nfrepo_head=$(git rev-parse HEAD)"
echo "expected_nfrepo_head=e0d4a6702e30dc715cc02b3fa868ee9129982868"
echo "nfrepo_tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
echo "producer_head=$(cd ~/nf-moss-ee1608 && git rev-parse HEAD)"
echo "producer_tracked_dirty=$(cd ~/nf-moss-ee1608 && git status --porcelain --untracked-files=no | wc -l)"
