#!/bin/bash
set +e
echo "=== CLOSE EE1505 WITHE VERIFY HUB START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "host=$(hostname)"
cd ~/nf-repo || exit 1
echo "--- 1 git ---"
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -3
echo "head_subject=$(git log -1 --format=%s)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "status_porcelain:"
git status --porcelain | head -30
echo "--- 2 REBASE-NEEDED top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- 3 demo96 hashes ---"
echo "index_sha256:"
sha256sum builds/demo96/index.html
echo "index_NF_SHIP_EE_1504_count=$(grep -o 'NF_SHIP_EE:1504' builds/demo96/index.html | wc -l)"
echo "index_all_NF_tokens:"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
echo "lite_sha256:"
sha256sum builds/demo96/lite.html
echo "lite_NF_SHIP_EE_1504_count=$(grep -o 'NF_SHIP_EE:1504' builds/demo96/lite.html | wc -l)"
echo "lite_all_NF_tokens:"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/lite.html | sort | uniq -c
echo "assets_1504_files=$(find builds/demo96/assets/1504 -type f 2>/dev/null | wc -l)"
echo "=== HUB DONE ==="
