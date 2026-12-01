#!/bin/bash
set +e
echo "=== CLOSE EE1407 RECON START (read-only) ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "EXPECTED_HEAD=f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "status_porcelain_all_count=$(git status --porcelain | wc -l)"
git status --porcelain | head -30
echo "--- REBASE-NEEDED in repo docs (hub) ---"
echo "repo_top_md_hits=$(grep -l 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
grep -rn 'REBASE-NEEDED' --include='*.md' . 2>/dev/null | head -20; echo "repo_grep_exit=$?"
echo "--- awsbox staging slot (read-only via hub route) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo SLOT:; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; echo index_NF:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo index_NF_count_total=$(grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | wc -l); echo full_NF:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c; echo full_NF_count_total=$(grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | wc -l)' 2>&1; echo "aws_exit=$?"
echo "EXPECTED_SLOT_INDEX=3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce"
echo "EXPECTED_SLOT_FULL=3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871"
echo "=== RECON DONE ==="
