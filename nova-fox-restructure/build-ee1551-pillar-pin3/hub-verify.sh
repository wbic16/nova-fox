#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== VERIFY EE1551 BUILD ==="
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
echo "--- demo102 index ---"
ls -l builds/demo102/index.html; sha256sum builds/demo102/index.html; wc -c builds/demo102/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo102/index.html | sort | uniq -c
echo "valued_token_count=$(grep -o 'NF_SHIP_EE:1532' builds/demo102/index.html | wc -l)"
sha256sum builds/demo102/cdp_test3.mjs
echo "--- demo103 existence ---"
if [ -e builds/demo103 ]; then echo "demo103 EXISTS"; else echo "demo103 FREE"; fi
echo "--- fox vision + glimpses legs L1770-1860 (numbered) ---"
sed -n '1770,1860p' builds/demo102/cdp_test3.mjs | cat -n
echo "--- raw L1790-1845 ---"
sed -n '1790,1845p' builds/demo102/cdp_test3.mjs
echo "=== DONE ==="
