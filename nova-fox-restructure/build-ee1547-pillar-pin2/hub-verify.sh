#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== VERIFY EE1547 BUILD ==="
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
echo "--- demo101 index ---"
ls -l builds/demo101/index.html; sha256sum builds/demo101/index.html; wc -c builds/demo101/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo101/index.html | sort | uniq -c
echo "valued_token_count=$(grep -o 'NF_SHIP_EE:1532' builds/demo101/index.html | wc -l)"
echo "--- demo trees ---"
ls -d builds/demo* 2>/dev/null | tail -20
for n in 102 103 104 105; do if [ -e "builds/demo$n" ]; then echo "demo$n EXISTS"; else echo "demo$n FREE"; fi; done
echo "--- strike leg L1100-1160 ---"
sed -n '1100,1160p' builds/demo101/cdp_test3.mjs | cat -n
echo "--- fox vision leg L1760-1830 ---"
sed -n '1760,1830p' builds/demo101/cdp_test3.mjs | cat -n
echo "--- check def ---"
grep -n "function check\|const check" builds/demo101/cdp_test3.mjs | head
echo "--- boss refs in cdp ---"
grep -n "boss" builds/demo101/cdp_test3.mjs | head -40
echo "--- hurtSeq / encounterState refs ---"
grep -n "hurtSeq\|encounterState\|monsterVisible\|familiarSeen" builds/demo101/cdp_test3.mjs | head -40
echo "=== DONE ==="
