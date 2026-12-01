#!/bin/bash
set +e
echo "=== CLOSE EE1429 RECON START (read-only) ==="
NOW=$(date +%s)
echo "hub_now=$(date -Is) unix=$NOW EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
echo "EXPECTED_HEAD=d115c749dc85e56f16daef5686350e7c5c9846c1"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
git log --oneline -3
echo "head_subject=$(git log -1 --pretty=%s)"
echo "lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "status_porcelain_all_count=$(git status --porcelain | wc -l)"
echo "--- untracked list ---"
git status --porcelain | grep '^??' || echo "no_untracked"
echo "--- all status porcelain ---"
git status --porcelain | head -50
echo "--- REBASE-NEEDED counts (repo top-level *.md) ---"
for f in *.md; do echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "repo_top_md_total=$(grep -c 'REBASE-NEEDED' *.md 2>/dev/null | awk -F: '{s+=$2} END {print s+0}')"
echo "--- demo82 NF_SHIP_EE:1427 ---"
echo "demo82_index_exists=$(test -f builds/demo82/index.html && echo yes || echo no)"
echo "demo82_sha256=$(sha256sum builds/demo82/index.html 2>/dev/null)"
echo "demo82_NF_SHIP_EE_1427_count=$(grep -o 'NF_SHIP_EE:1427' builds/demo82/index.html 2>/dev/null | wc -l)"
echo "demo82_all_NF_tokens:"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo82/index.html 2>/dev/null | sort | uniq -c
echo "demo82_NF_count_total=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo82/index.html 2>/dev/null | wc -l)"
echo "--- processes ---"
echo "ps_matching_demo82_consumer_nova:"
ps aux | grep -E 'consumer|nova-fox|demo82' | grep -v grep || echo "none_matching_demo82_consumer_nova"
echo "ps_broad_standing (for unrelated classification):"
ps aux | grep -E 'jenkins|http.server|sq ' | grep -v grep | head -40 || echo "none_broad"
echo "--- awsbox staging + webroot via hub route ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo STAGED; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; echo staged_index_NF1427_count=$(grep -o "NF_SHIP_EE:1427" ~/fox-phext-launch/site/index.html | wc -l); echo staged_index_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1; echo webroot_index_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c; echo webroot_assets_1427:; ls -ld /sites/web/fox.phext.io/assets/1427 2>&1; echo webroot_assets_list:; ls /sites/web/fox.phext.io/assets 2>&1 | head -20' 2>&1
echo "aws_exit=$?"
echo "EXPECTED_SLOT_INDEX=27308e4e2be4c31c6efa1bd7baa978f3406d1edbc9e99f5c6b33256c035e7941"
echo "EXPECTED_SLOT_FULL=0d23dd094c44c61a5e880822b1fc27d1941c97698d8fd86b95bcf03f19cb4e14"
echo "EXPECTED_WEBROOT_INDEX=3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce"
echo "EXPECTED_WEBROOT_FULL=3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871"
NOW2=$(date +%s)
echo "hub_end=$(date -Is) unix=$NOW2 EE_END=$(( ( NOW2 - 1795327200 ) / 420 + 1 ))"
echo "=== RECON DONE ==="
