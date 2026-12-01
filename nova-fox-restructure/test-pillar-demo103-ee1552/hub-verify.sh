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
git log --oneline -8
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
echo "expected_head=2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b"
echo "===DIFF demo103 HEAD (working tree vs committed)==="
git diff --stat HEAD -- builds/demo103/ ; echo "diff_exit=$?"
git diff --name-only HEAD -- builds/demo103/ ; echo "diff_names_done"
echo "demo103_status:"; git status --porcelain -- builds/demo103/
echo "===DIFF demo103 vs demo102 (committed)==="
git diff --stat HEAD -- builds/demo102/ builds/demo103/ | head -20
git diff --name-only HEAD~1 HEAD -- builds/demo103/ builds/demo102/ 2>/dev/null | head -20
echo "demo103_present:"; ls -d builds/demo103 2>&1
echo "index_sha=$(sha256sum builds/demo103/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo103/index.html)"
echo "expected_index_sha=8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5"
echo "expected_index_size=6280784"
echo "stamp_count_NF_SHIP_EE1532=$(grep -o 'NF_SHIP_EE:1532' builds/demo103/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo103/index.html | head -5
echo "cdp_sha=$(sha256sum builds/demo103/cdp_test3.mjs | cut -d' ' -f1)"
echo "expected_cdp_sha=9b2462eea6606b265ac43e9b8620dbdf59c51d39453bdc17db9472cd62591d3c"
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9596-9615==="
for p in $(seq 9596 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo103 || exit 9
node test3.mjs > /tmp/nf-pillar103-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf-pillar103-unit.txt
grep -E "passed|failed" /tmp/nf-pillar103-unit.txt | tail -10
echo "pillar_checks=$(grep -c 'pillar:' /tmp/nf-pillar103-unit.txt)"
grep -E "pillar:" /tmp/nf-pillar103-unit.txt | head -60
