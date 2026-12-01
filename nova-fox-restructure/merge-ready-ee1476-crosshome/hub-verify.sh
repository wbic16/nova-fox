#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE (shell)==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===TIME EE (python3, requested formula)==="
python3 -c "import time,math; now=time.time(); print('now_unix=%.3f' % now); print('EE=%d' % (math.floor((now-1795327200)/420)+1))"
echo "===FETCH==="
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_begin"
git ls-remote origin exo; echo "lsremote_exit=$?"
echo "lsremote_end"
echo "===LOG==="
git log --oneline -6
echo "===STATUS==="
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
echo "tracked_dirty_lines_begin"
git status --porcelain --untracked-files=no
echo "tracked_dirty_lines_end"
echo "all_status_head20_begin"
git status --porcelain | head -20
echo "all_status_head20_end"
echo "===ANCESTORS==="
for c in 278383929f4fef6212b76ccd2705651708d53009 039e1b995a7ad11b436679f67ffdaca5c56eaaf1; do
  if git merge-base --is-ancestor $c HEAD; then echo "ancestor $c YES"; else echo "ancestor $c NO exit=$?"; fi
  echo "commit $c subject: $(git log -1 --oneline $c 2>&1)"
done
echo "head_equals_039e1b9:"
if [ "$(git rev-parse HEAD)" = "039e1b995a7ad11b436679f67ffdaca5c56eaaf1" ]; then echo "YES"; else echo "NO"; fi
echo "===DIFF 8b14131..039e1b9==="
echo "base_full=$(git rev-parse 8b141318e70ed36cd82b3763e3b708e862e7df91 2>&1)"
echo "diff_stat_begin"
git diff --stat 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1
echo "diff_stat_end"
echo "diff_name_status_begin"
git diff --name-status 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1
echo "diff_name_status_end"
echo "diff_name_only_begin"
git diff --name-only 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1
echo "diff_name_only_end"
echo "per_commit_stat_begin"
git log --stat --oneline 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1
echo "per_commit_stat_end"
echo "===DIFF vs CURRENT HEAD (if advanced)==="
echo "diff_head_name_only_begin"
git diff --name-only 8b141318e70ed36cd82b3763e3b708e862e7df91..HEAD
echo "diff_head_name_only_end"
echo "commits_after_039e1b9_begin"
git log --oneline 039e1b995a7ad11b436679f67ffdaca5c56eaaf1..HEAD
echo "commits_after_039e1b9_end"
echo "diff_039e1b9_to_HEAD_touching_cdp_begin"
git diff --name-only 039e1b995a7ad11b436679f67ffdaca5c56eaaf1..HEAD -- builds/demo93/cdp_test3.mjs
echo "diff_039e1b9_to_HEAD_touching_cdp_end (empty means no touch)"
echo "===REBASE-NEEDED top-level md==="
echo "files_checked:"; ls -1 *.md 2>&1
grep -c "REBASE-NEEDED" *.md 2>&1; echo "grep_exit=$?"
echo "total_REBASE_NEEDED=$(grep -h -c "REBASE-NEEDED" *.md 2>/dev/null | awk '{s+=$1} END {print s+0}')"
echo "grep_lines_begin"
grep -n "REBASE-NEEDED" *.md 2>&1 | head -20
echo "grep_lines_end"
echo "===DEMO93 HASHES / TOKEN==="
ls -d builds/demo93 2>&1
echo "index_sha256=$(sha256sum builds/demo93/index.html | cut -d' ' -f1)"
echo "index_sha256_short=$(sha256sum builds/demo93/index.html | cut -c1-16)"
echo "cdp_sha256=$(sha256sum builds/demo93/cdp_test3.mjs | cut -d' ' -f1)"
echo "cdp_sha256_short=$(sha256sum builds/demo93/cdp_test3.mjs | cut -c1-16)"
echo "NF_SHIP_EE_token_count=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo93/index.html | wc -l)"
echo "NF_SHIP_EE_tokens_begin"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo93/index.html | head -5
echo "NF_SHIP_EE_tokens_end"
echo "===DONE==="
