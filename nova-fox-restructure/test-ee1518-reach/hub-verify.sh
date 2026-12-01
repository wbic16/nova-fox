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
git status --porcelain | head -20
echo "expected_head=8226b6ff3ae8f955850fbed9aacb0e010e362751"
echo "demo98_present:"; ls -d builds/demo98 2>&1
echo "index_sha=$(sha256sum builds/demo98/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo98/index.html)"
echo "expected_index_sha=4ec8fe01eb9947e27e71af16423d3e83eb72fb8b9e5eef1a18edbc6deb2f009d"
echo "expected_index_size=6273493"
echo "stamp_count_NF_SHIP_EE1513=$(grep -o 'NF_SHIP_EE:1513' builds/demo98/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo98/index.html | head -5
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9595-9615==="
for p in $(seq 9595 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo98 || exit 9
node test3.mjs > /tmp/nf1518-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf1518-unit.txt
grep -E "passed|failed" /tmp/nf1518-unit.txt | tail -10
echo "reach_checks=$(grep -c 'reach:' /tmp/nf1518-unit.txt)"
grep -E "reach:" /tmp/nf1518-unit.txt | head -50
