#!/bin/bash
set +e
echo "=== RECON EE1559 demo107 START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -30
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "REBASE $f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "demo107_on_exo_ls_tree:"; git ls-tree --name-only HEAD builds/ | grep -x 'builds/demo107' || echo "demo107 NOT on exo HEAD"
echo "demo107_dir_exists:"; ls -d builds/demo107 2>&1
echo "demo106_on_exo:"; git ls-tree --name-only HEAD builds/ | grep -x 'builds/demo106' || echo "demo106 NOT on exo HEAD"
echo "branches ee1555:"; git ls-remote origin | grep -E 'ee1555' || echo "none"
echo "demo105_index_sha=$(sha256sum builds/demo105/index.html)"
echo "demo105_bytes=$(stat -c %s builds/demo105/index.html)"
echo "NF_SHIP demo105:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo105/index.html | sort | uniq -c
echo "--- narration leg ---"
grep -n "Joy beats ready" builds/demo105/cdp_test3.mjs
sed -n '380,400p' builds/demo105/cdp_test3.mjs | cat -n
echo "--- fox vision legs context ---"
grep -n "out of phase\|beyond subspace range\|familiarSeen\|familiar beyond" builds/demo105/cdp_test3.mjs
sed -n '1780,1840p' builds/demo105/cdp_test3.mjs | cat -n
echo "--- slope leg ---"
grep -n "slope probe" builds/demo105/cdp_test3.mjs
sed -n '2095,2140p' builds/demo105/cdp_test3.mjs | cat -n
echo "=== RECON DONE ==="
