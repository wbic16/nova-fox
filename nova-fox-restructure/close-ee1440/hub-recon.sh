#!/bin/bash
set +e
echo "=== CLOSE EE1440 RECON START (read-only) ==="
NOW=$(date +%s)
echo "hub_now=$(date -Is) unix=$NOW EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
echo "EXPECTED_HEAD=cb394e900a8b3f3873967a65a3d466e0da1d40d8"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
git log --oneline -5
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
echo "--- demo86 NF_SHIP_EE:1440 ---"
echo "demo86_index_exists=$(test -f builds/demo86/index.html && echo yes || echo no)"
echo "demo86_sha256=$(sha256sum builds/demo86/index.html 2>/dev/null)"
echo "demo86_NF_SHIP_EE_1440_count=$(grep -o 'NF_SHIP_EE:1440' builds/demo86/index.html 2>/dev/null | wc -l)"
echo "demo86_all_NF_tokens:"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo86/index.html 2>/dev/null | sort | uniq -c
echo "demo86_NF_count_total=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo86/index.html 2>/dev/null | wc -l)"
echo "--- processes ---"
echo "ps_matching_demo86_consumer_nova:"
ps aux | grep -E 'consumer|nova-fox|demo86' | grep -v grep || echo "none_matching_demo86_consumer_nova"
echo "ps_broad_standing (for unrelated classification):"
ps aux | grep -E 'jenkins|http.server|sq ' | grep -v grep | head -40 || echo "none_broad"
echo "--- awsbox staging + webroot via hub route ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo STAGED; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; echo staged_index_NF1440_count=$(grep -o "NF_SHIP_EE:1440" ~/fox-phext-launch/site/index.html | wc -l); echo staged_index_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1; echo webroot_index_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c; echo webroot_full_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | sort | uniq -c; echo webroot_assets_1440:; ls -ld /sites/web/fox.phext.io/assets/1440 2>&1; echo webroot_assets_1427:; ls -ld /sites/web/fox.phext.io/assets/1427 2>&1; echo webroot_assets_list:; ls /sites/web/fox.phext.io/assets 2>&1 | head -20' 2>&1
echo "aws_exit=$?"
echo "EXPECTED_SLOT_INDEX=bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4"
echo "EXPECTED_SLOT_FULL=10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735"
NOW2=$(date +%s)
echo "hub_end=$(date -Is) unix=$NOW2 EE_END=$(( ( NOW2 - 1795327200 ) / 420 + 1 ))"
echo "=== RECON DONE ==="
