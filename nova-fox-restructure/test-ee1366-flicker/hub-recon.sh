#!/bin/bash
set +e
echo "=== TEST EE1366 FLICKER RECON+UNIT START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- PRIORITY: REBASE-NEEDED in hub ~/nf-repo top-level *.md ---"
ls ~/nf-repo/*.md 2>/dev/null
grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null; echo "grep_nf_repo_exit=$?"
grep "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | head -20
echo "count_nf_repo_top_md=$(grep -h "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | wc -l)"
echo "--- PRIORITY: REBASE-NEEDED in hub home *.md ---"
ls ~/*.md 2>/dev/null
echo "count_home_top_md=$(grep -h "REBASE-NEEDED" ~/*.md 2>/dev/null | wc -l)"
grep "REBASE-NEEDED" ~/*.md 2>/dev/null | head -20
echo "--- nf-flicker verify ---"
cd ~/nf-flicker || exit 1
echo "branch=$(git branch --show-current)"
echo "head=$(git rev-parse HEAD)"
echo "head_short=$(git rev-parse --short HEAD)"
git status --porcelain | head -30; echo "status_lines=$(git status --porcelain | wc -l)"
ls -d builds/demo74 2>&1
echo "--- NF_SHIP_EE in demo74 index.html ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo74/index.html 2>&1 | sort | uniq -c
echo "nf_ship_count=$(grep -o "NF_SHIP_EE:[0-9]*" builds/demo74/index.html 2>/dev/null | wc -l)"
echo "--- fetch origin exo (check only) ---"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "expected_base=ebd9b62870ca8fa9e9beb96afdc8ff7fee677707"
echo "--- UNIT demo74 ---"
cd ~/nf-flicker/builds/demo74 || exit 1
node test3.mjs > /tmp/unit-ee1366.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1366.log | tail -10
tail -10 /tmp/unit-ee1366.log
echo "=== RECON+UNIT DONE ==="
