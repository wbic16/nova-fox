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
echo "expected_head=e334234c2761bbe49d136b9f175b6b78e14b6fc5"
echo "demo99_present:"; ls -d builds/demo99 2>&1
echo "index_sha=$(sha256sum builds/demo99/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo99/index.html)"
echo "expected_index_sha=866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3"
echo "expected_index_size=6276820"
echo "stamp_count_NF_SHIP_EE1522=$(grep -o 'NF_SHIP_EE:1522' builds/demo99/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | head -5
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9595-9615==="
for p in $(seq 9595 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo99 || exit 9
node test3.mjs > /tmp/nf1526-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf1526-unit.txt
grep -E "passed|failed" /tmp/nf1526-unit.txt | tail -10
echo "pale_checks=$(grep -c 'pale:' /tmp/nf1526-unit.txt)"
grep -E "pale:" /tmp/nf1526-unit.txt | head -50
