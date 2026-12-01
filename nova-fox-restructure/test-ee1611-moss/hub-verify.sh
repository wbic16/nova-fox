#!/bin/bash
set +e
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===PRODUCER WORKTREE ~/nf-moss-ee1608==="
cd ~/nf-moss-ee1608 || exit 9
echo "producer_branch=$(git rev-parse --abbrev-ref HEAD)"
echo "producer_head=$(git rev-parse HEAD)"
echo "expected_producer_head=58215d2bea0c8df92a6dcf014c529081948ba3db"
echo "producer_tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
echo "demo127_present:"; ls -d builds/demo127 2>&1
echo "index_sha=$(sha256sum builds/demo127/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo127/index.html)"
echo "expected_index_sha=69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc"
echo "expected_index_size=6488951"
echo "stamp_count_NF_SHIP_EE1603=$(grep -o 'NF_SHIP_EE:1603' builds/demo127/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo127/index.html | head -5
echo "stamp_total_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo127/index.html | wc -l)"
echo "===NF-REPO==="
cd ~/nf-repo || exit 9
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "expected_nfrepo_head=e0d4a6702e30dc715cc02b3fa868ee9129982868"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
echo "demo127_in_nfrepo:"; ls -d builds/demo127 2>&1
echo "===REBASE-NEEDED (top-level *.md in ~/nf-repo)==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9596-9615==="
for p in $(seq 9596 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT (producer worktree)==="
cd ~/nf-moss-ee1608/builds/demo127 || exit 9
node test3.mjs > /tmp/nf-moss127-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf-moss127-unit.txt
grep -E "passed|failed" /tmp/nf-moss127-unit.txt | tail -10
echo "moss_checks=$(grep -c 'moss:' /tmp/nf-moss127-unit.txt)"
echo "===TIME EE VERIFY END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
