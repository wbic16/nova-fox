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
echo "expected_head=fc375adfa727bdd46235267ff1457fbcfce8b704"
echo "demo97_present:"; ls -d builds/demo97 2>&1
echo "index_sha=$(sha256sum builds/demo97/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo97/index.html)"
echo "expected_index_sha=3dc89b0e9730ee6bb828c77d1ab2c3cfd9d07e18d8c23bf335f72aa794c7bb65"
echo "expected_index_size=6270275"
echo "stamp_count_NF_SHIP_EE1504=$(grep -o 'NF_SHIP_EE:1504' builds/demo97/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo97/index.html | head -5
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9595-9615==="
for p in $(seq 9595 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo97 || exit 9
node test3.mjs > /tmp/nf1509-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf1509-unit.txt
grep -E "passed|failed" /tmp/nf1509-unit.txt | tail -10
echo "bloom_checks=$(grep -c 'bloom:' /tmp/nf1509-unit.txt)"
grep -E "bloom:" /tmp/nf1509-unit.txt | head -50
