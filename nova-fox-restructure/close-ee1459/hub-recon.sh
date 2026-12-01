#!/bin/bash
set +e
echo "=== CLOSE EE1459 RECON START (read-only) ==="
NOW=$(date +%s)
echo "hub_now=$(date -Is) unix=$NOW EE_NOW=$(( ( NOW - 1795327200 ) / 420 + 1 ))"
echo "EXPECTED_HEAD=b31397578673e0af4bd6ffa24adb063d79b65166"
echo "EXPECTED_STAGED_FULL=0589816ffcf0bda7ab6e79867a14b58a7ac3ac97844f776c87567d48bd8910e7"
echo "EXPECTED_STAGED_INDEX=701872441fb2bf2cbebe7123b65ef814df8c8438851bc1c78db067a472a06b33"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
git log --oneline -8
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
echo "--- builds/ trees carrying NF_SHIP_EE:1458 ---"
echo "builds_listing:"
ls builds/ 2>&1 | head -100
found1458=""
for d in builds/*/; do
  idx="${d}index.html"
  if [ -f "$idx" ]; then
    c=$(grep -o 'NF_SHIP_EE:1458' "$idx" 2>/dev/null | wc -l)
    if [ "$c" != "0" ]; then
      echo "CARRIER ${d} count1458=$c sha256=$(sha256sum "$idx")"
      echo "  all_NF_tokens:"
      grep -o 'NF_SHIP_EE:[0-9]*' "$idx" 2>/dev/null | sort | uniq -c
      if [ "$c" = "1" ]; then found1458="${found1458} ${d}"; fi
    fi
  fi
done
echo "builds_trees_with_exactly_1x_1458:${found1458:- NONE}"
echo "--- demo91 (source tree named in task) ---"
echo "demo91_index_exists=$(test -f builds/demo91/index.html && echo yes || echo no)"
echo "demo91_sha256=$(sha256sum builds/demo91/index.html 2>/dev/null)"
echo "demo91_NF1458_count=$(grep -o 'NF_SHIP_EE:1458' builds/demo91/index.html 2>/dev/null | wc -l)"
echo "demo91_all_NF_tokens:"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo91/index.html 2>/dev/null | sort | uniq -c || echo "none"
echo "--- worktree ~/nf-ship-ee1456 ---"
echo "ship_worktree_exists=$(test -d ~/nf-ship-ee1456 && echo yes || echo no)"
ls -ld ~/nf-ship-ee1456 2>&1
echo "ship_worktree_listing:"
ls ~/nf-ship-ee1456 2>&1 | head -50
# look for index.html candidates in worktree (top level and builds/demo*)
for idx in ~/nf-ship-ee1456/index.html ~/nf-ship-ee1456/builds/*/index.html; do
  if [ -f "$idx" ]; then
    c=$(grep -o 'NF_SHIP_EE:1458' "$idx" 2>/dev/null | wc -l)
    echo "WT_CANDIDATE $idx count1458=$c sha256=$(sha256sum "$idx")"
    grep -o 'NF_SHIP_EE:[0-9]*' "$idx" 2>/dev/null | sort | uniq -c
  fi
done
if [ -d ~/nf-ship-ee1456/.git ] || [ -f ~/nf-ship-ee1456/.git ]; then
  echo "ship_worktree_branch=$(git -C ~/nf-ship-ee1456 branch --show-current 2>&1)"
  echo "ship_worktree_head=$(git -C ~/nf-ship-ee1456 rev-parse HEAD 2>&1)"
fi
echo "git_worktree_list:"
git worktree list 2>&1
echo "--- awsbox staging + webroot via hub route ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'echo STAGED; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; echo staged_index_NF1458_count=$(grep -o "NF_SHIP_EE:1458" ~/fox-phext-launch/site/index.html | wc -l); echo staged_index_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; echo staged_full_NF1458_count=$(grep -o "NF_SHIP_EE:1458" ~/fox-phext-launch/site/nova-fox-full.html | wc -l); echo staged_full_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1; echo webroot_index_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c; echo webroot_full_all_NF:; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | sort | uniq -c; echo webroot_assets_1458:; ls -ld /sites/web/fox.phext.io/assets/1458 2>&1; echo webroot_assets_list:; ls /sites/web/fox.phext.io/assets 2>&1 | head -30' 2>&1
echo "aws_exit=$?"
NOW2=$(date +%s)
echo "hub_end=$(date -Is) unix=$NOW2 EE_END=$(( ( NOW2 - 1795327200 ) / 420 + 1 ))"
echo "=== RECON DONE ==="
