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
echo "expected_head=615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37"
echo "===DIFF demo101 615cbf1..HEAD==="
git diff --stat 615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37..HEAD -- builds/demo101/ ; echo "diff_exit=$?"
git diff --name-only 615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37..HEAD -- builds/demo101/ ; echo "diff_names_done"
echo "demo101_present:"; ls -d builds/demo101 2>&1
echo "index_sha=$(sha256sum builds/demo101/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo101/index.html)"
echo "expected_index_sha=8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5"
echo "expected_index_size=6280784"
echo "stamp_count_NF_SHIP_EE1532=$(grep -o 'NF_SHIP_EE:1532' builds/demo101/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo101/index.html | head -5
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9596-9615==="
for p in $(seq 9596 9615); do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo101 || exit 9
node test3.mjs > /tmp/nf-pillar101-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf-pillar101-unit.txt
grep -E "passed|failed" /tmp/nf-pillar101-unit.txt | tail -10
echo "pillar_checks=$(grep -c 'pillar:' /tmp/nf-pillar101-unit.txt)"
grep -E "pillar:" /tmp/nf-pillar101-unit.txt | head -60
