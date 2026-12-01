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
echo "expected_head=2534bfef98af0fa06649786043af8390b479f1fe"
echo "demo96_present:"; ls -d builds/demo96 2>&1
echo "index_sha=$(sha256sum builds/demo96/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo96/index.html)"
echo "expected_index_sha=09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46"
echo "expected_index_size=6266989"
echo "stamp_count_NF_SHIP_EE1494=$(grep -o 'NF_SHIP_EE:1494' builds/demo96/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | head -5
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9594-9610==="
for p in 9594 9595 9596 9597 9598 9599 9600 9601 9602 9603 9604 9605 9606 9607 9608 9609 9610; do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo96 || exit 9
node test3.mjs > /tmp/nf1499-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf1499-unit.txt
grep -E "passed|failed" /tmp/nf1499-unit.txt | tail -10
echo "withe_checks=$(grep -c 'withe:' /tmp/nf1499-unit.txt)"
grep -E "withe:" /tmp/nf1499-unit.txt | head -50
