#!/bin/bash
set +e
echo "=== RECON EE1399 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -5
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
echo "EXPECTED:9b41c256db8159f1dd8ba7be5f439fcadcf98a4c"
git log --oneline -3
echo "--- demo79 present ---"
ls -d builds/demo79 2>&1
ls builds/demo79 2>&1 | head -20
echo "--- index sha ---"
sha256sum builds/demo79/index.html 2>&1
echo "EXPECTED_SHA:38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f"
echo "--- NF_SHIP_EE count ---"
grep -o "NF_SHIP_EE:1390" builds/demo79/index.html 2>/dev/null | wc -l
grep -o "NF_SHIP_EE:[0-9]*" builds/demo79/index.html 2>/dev/null | sort | uniq -c
echo "--- tracked dirty count ---"
git status --porcelain | grep -v '^??' | wc -l
git status --porcelain | head -30
echo "--- diff demo78..demo79 files ---"
git diff --stat 92682420128ac7fb9410793a499fb5cd679754cf HEAD 2>/dev/null | head -20
git diff --name-only 92682420128ac7fb9410793a499fb5cd679754cf HEAD 2>/dev/null
echo "--- REBASE-NEEDED grep hub nf-repo ---"
grep -rn "REBASE-NEEDED" ~/nf-repo --include="*.md" 2>/dev/null | head -20; echo "nf_repo_rebase_grep_exit=$?"
grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | grep -v ':0' ; echo "count_done"
echo "--- REBASE-NEEDED grep hub home *.md ---"
grep -l "REBASE-NEEDED" ~/*.md 2>/dev/null; echo "home_md_rebase_exit=$?"
grep -rn "REBASE-NEEDED" ~ --max-depth=2 --include="*.md" 2>/dev/null | head -20
echo "REBASE_NEEDED_EXPLICIT_COUNT_NF_REPO:$(grep -rn 'REBASE-NEEDED' ~/nf-repo --include='*.md' 2>/dev/null | wc -l)"
echo "REBASE_NEEDED_EXPLICIT_COUNT_HOME_MD:$(grep -rn 'REBASE-NEEDED' ~ --max-depth=2 --include='*.md' 2>/dev/null | wc -l)"
echo "=== UNIT ==="
cd ~/nf-repo/builds/demo79 || exit 1
node test3.mjs > /tmp/unit-ee1399.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1399.log | tail -5
tail -5 /tmp/unit-ee1399.log
echo "=== RECON+UNIT DONE ==="
