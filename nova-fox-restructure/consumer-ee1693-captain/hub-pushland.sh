#!/bin/bash
set +e
echo "=== CONSUMER EE1693 PUSH LAND+BUILD ==="
cd ~/nf-consumer-ee1693 || exit 1
echo "head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
git fetch origin exo 2>&1; echo "origin_exo_before=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
rm -rf ~/nf-repo/builds/demo160; echo "materialized_copy_removed=$([ -d ~/nf-repo/builds/demo160 ] && echo NO || echo YES)"
echo "nf_repo_tracked_dirty=$(git -C ~/nf-repo status --porcelain | grep -v '^??' | wc -l)"
echo "=== PUSH DONE ==="
