#!/bin/bash
set +e
echo "=== PRODUCER EE1640 F98-FRESH RECON ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_EXO=c443d5c6ed614e9a3d58d726ed7b4a103bd88669"
echo "lsremote_f98=$(git ls-remote origin ee1637-fgame98-rebase)"
echo "EXPECTED_F98=5235bb389f73a467f6219ef2574861eb300c9022"
echo "consumer_ee1638_local=$(git rev-parse --verify consumer-ee1638 2>/dev/null || echo MISSING)"
echo "EXPECTED_CONSUMER=b32bf55519a54cf2659deba2ceb0e02f745e6f13"
echo "consumer_ee1633_local=$(git rev-parse --verify consumer-ee1633 2>/dev/null || echo MISSING)"
echo "EXPECTED_BASE=257d7d9b2a10a0c063307e363d8edd403dcdb7d3"
echo "--- consumer worktree ---"
git -C ~/nf-consumer-ee1638 rev-parse HEAD 2>&1
git -C ~/nf-consumer-ee1638 status --porcelain 2>&1 | head -5
echo "consumer_status_lines=$(git -C ~/nf-consumer-ee1638 status --porcelain 2>/dev/null | wc -l)"
echo "demo145_exists=$([ -d ~/nf-consumer-ee1638/builds/demo145 ] && echo YES || echo NO)"
echo "demo145_index_sha=$(sha256sum ~/nf-consumer-ee1638/builds/demo145/index.html 2>/dev/null)"
echo "EXPECTED_DEMO145_INDEX=97bbce6abf28eab82eb8fc96a1e07a3efa601b0dbe664593a8a6c102dac4c937"
echo "demo145_NF=$(grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-consumer-ee1638/builds/demo145/index.html | sort | uniq -c)"
echo "--- worktrees ---"
git worktree list
echo "--- demo146 free check ---"
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo146" ] && echo "demo146 IN $wt"; done
echo "nf_repo_builds:"; ls ~/nf-repo/builds/
echo "remote_builds_exo:"; git ls-tree --name-only origin/exo builds/
echo "remote_branches_with_demo146:"
for b in $(git ls-remote origin 'refs/heads/*' | awk '{print $2}'); do git ls-tree --name-only ${b#refs/heads/} builds/ 2>/dev/null | grep -q demo146 && echo "demo146 on $b"; done
echo "lsremote_all:"; git ls-remote origin | head -30
echo "producer_wt_exists=$([ -d ~/nf-producer-ee1640-f98fresh ] && echo YES || echo NO)"
echo "nf_repo_tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== RECON DONE ==="
