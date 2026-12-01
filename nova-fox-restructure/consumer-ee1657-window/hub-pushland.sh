#!/bin/bash
set +e
echo "=== CONSUMER EE1657 PUSH LAND ==="
cd ~/nf-consumer-ee1657 || exit 1
echo "land_commit=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
git fetch origin exo 2>&1; echo "origin_exo_before=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
rm -rf ~/nf-repo/builds/demo154; echo "materialized_copy_removed=$([ -d ~/nf-repo/builds/demo154 ] && echo NO || echo YES)"
echo "nf_repo_tracked_dirty=$(git -C ~/nf-repo status --porcelain | grep -v '^??' | wc -l)"
echo "=== PUSH LAND DONE ==="
