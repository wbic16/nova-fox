#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
echo "expected_head=e80a801fff42f893792ab9974c368d66479e51d4"
echo "demo116_present:"; ls -d builds/demo116 2>&1
echo "demo116_status:"; git status --porcelain -- builds/demo116/
echo "index_sha=$(sha256sum builds/demo116/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo116/index.html)"
echo "expected_index_sha=f0fbb2239902cbf01387bb4383229ce3d8a5f737a268876493a7a091c9e8b9fd"
echo "expected_index_size=6446350"
echo "stamp_count_NF_SHIP_EE1581=$(grep -o 'NF_SHIP_EE:1581' builds/demo116/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo116/index.html | head -5
echo "stamp_total_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo116/index.html | wc -l)"
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9596-9615==="
for p in $(seq 9596 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo116 || exit 9
node test3.mjs > /tmp/nf-mesa116-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf-mesa116-unit.txt
grep -E "passed|failed" /tmp/nf-mesa116-unit.txt | tail -10
echo "mesa_checks=$(grep -c 'mesa:' /tmp/nf-mesa116-unit.txt)"
