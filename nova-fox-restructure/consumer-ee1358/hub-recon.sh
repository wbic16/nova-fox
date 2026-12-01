#!/bin/bash
set +e
echo "=== CONSUMER EE1358 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
echo "head_before=$(git rev-parse HEAD)"
echo "lsremote_before=$(git ls-remote origin exo)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "head_after_fetch=$(git rev-parse HEAD)"
echo "tracked_status:"; git status --porcelain | grep -v '^??'; echo "tracked_count=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "all_status:"; git status --porcelain | head -20
echo "--- partnames worktree ---"
git worktree list | grep -i partnames
echo "partnames_head=$(git -C ~/nf-partnames rev-parse HEAD 2>&1)"
echo "partnames_parent=$(git -C ~/nf-partnames rev-parse HEAD^ 2>&1)"
echo "partnames_status_count=$(git -C ~/nf-partnames status --porcelain 2>&1 | wc -l)"
git -C ~/nf-partnames log --oneline -3 2>&1
echo "--- diff b2e8cff vs f8edfcd ---"
git diff --stat f8edfcdb26f454953335c2c23695323317648f8f b2e8cffea2326c287881227b7f26a25d255c922c 2>&1
git diff f8edfcdb26f454953335c2c23695323317648f8f b2e8cffea2326c287881227b7f26a25d255c922c 2>&1
echo "--- REBASE-NEEDED grep (repo md) ---"
grep -r "REBASE-NEEDED" ~/nf-repo --include="*.md" 2>/dev/null | head; echo "grep_done"
echo "--- jenkins running check / japi ---"
ls ~/*japi* ~/hub-japi.sh 2>/dev/null; find ~ -maxdepth 2 -name "*japi*" 2>/dev/null | head
cat ~/hub-japi.sh 2>/dev/null | head -40
echo "--- install.sh search ---"
find ~/nf-repo -path "*fox-launch*" | head -20
find ~ -maxdepth 3 -name "install.sh" 2>/dev/null | head
echo "--- awsbox current staging (via hub ssh) ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'ls ~/fox-phext-launch/; ls ~/fox-phext-launch/site/ | head; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html 2>/dev/null; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; cat ~/fox-phext-launch/install.sh 2>/dev/null | head -60' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
