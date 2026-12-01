#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== VERIFY EE1543 BUILD ==="
date -Is; python3 -c "import time; n=int(time.time()); print('EE_NOW', (n-1795327200)//420+1)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "ls_remote:"; git ls-remote origin exo
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -40
echo "--- REBASE-NEEDED top-level md ---"
total=0; for f in *.md; do [ -f "$f" ] && c=$(grep -c "REBASE-NEEDED" "$f"); echo "$f $c"; total=$((total+c)); done; echo "REBASE_TOTAL=$total"
echo "--- demo100 index ---"
ls -l builds/demo100/index.html; sha256sum builds/demo100/index.html; wc -c builds/demo100/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo100/index.html | sort | uniq -c
echo "--- demo trees ---"
ls -d builds/demo* 2>/dev/null | tail -20
for n in 101 102 103 104 105; do if [ -e "builds/demo$n" ]; then echo "demo$n EXISTS"; else echo "demo$n FREE"; fi; done
echo "--- 4242 occurrences in demo100 cdp_test3.mjs ---"
grep -n "4242" builds/demo100/cdp_test3.mjs
echo "--- menu leg excerpt ---"
sed -n '2240,2300p' builds/demo100/cdp_test3.mjs
echo "--- scoreNow def ---"
grep -n "scoreNow" builds/demo100/game3.js builds/demo100/cdp_test3.mjs | head -20
echo "=== DONE ==="
