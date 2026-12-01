#!/bin/bash
set +e
echo "=== CLOSE EE1415 RECON START (read-only) ==="
NOW=$(date +%s)
echo "hub_now=$(date -Is) unix=$NOW EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
echo "EXPECTED_HEAD=500eb1da36b48722630f509918dc7f1a8032369f"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
echo "head=$(git rev-parse HEAD)"
git log --oneline -3
echo "head_subject=$(git log -1 --pretty=%s)"
echo "lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "status_porcelain_all_count=$(git status --porcelain | wc -l)"
git status --porcelain | head -30
echo "--- REBASE-NEEDED counts ---"
echo "repo_top_md_count=$(grep -c 'REBASE-NEEDED' *.md 2>/dev/null | awk -F: '{s+=$2} END {print s+0}')"
grep -c 'REBASE-NEEDED' *.md 2>/dev/null
echo "hub_home_top_md_count=$(grep -c 'REBASE-NEEDED' ~/*.md 2>/dev/null | awk -F: '{s+=$2} END {print s+0}')"
grep -c 'REBASE-NEEDED' ~/*.md 2>/dev/null
echo "--- demo81 NF_SHIP_EE ---"
echo "demo81_index_exists=$(test -f builds/demo81/index.html && echo yes || echo no)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo81/index.html 2>/dev/null | sort | uniq -c
echo "demo81_NF_count_total=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo81/index.html 2>/dev/null | wc -l)"
echo "--- processes ---"
echo "ps_matching:"
ps aux | grep -E 'consumer|nova-fox|demo81|jenkins|http.server|sq ' | grep -v grep || echo "none_from_ps_grep"
echo "--- awsbox staging via hub route ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; echo index_NF:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo index_NF_count_total=$(grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | wc -l)' 2>&1
echo "aws_exit=$?"
echo "EXPECTED_SLOT_INDEX=4f48df0cf7111b056f8274973f94ed7825c4d714c5efbed19eac343bb3e80047"
echo "EXPECTED_SLOT_FULL=6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990"
NOW2=$(date +%s)
echo "hub_end=$(date -Is) unix=$NOW2 EE_END=$(( ( NOW2 - 1795327200 ) / 420 + 1 ))"
echo "=== RECON DONE ==="
