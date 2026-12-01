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
echo "expected_head=f4afc5951f2bc48752dacc995a801d423e654f30"
echo "demo95_present:"; ls -d builds/demo95 2>&1
echo "index_sha=$(sha256sum builds/demo95/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo95/index.html)"
echo "expected_index_sha=1fda39a6e93aa2d718ed7ced410845eb418497bf33fd372f393c987868d9d765"
echo "expected_index_size=6263786"
echo "stamp_count_NF_SHIP_EE1487=$(grep -o 'NF_SHIP_EE:1487' builds/demo95/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo95/index.html | head -5
echo "===REBASE-NEEDED==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "===PORT CHECK 9593-9602==="
for p in 9593 9594 9595 9596 9597 9598 9599 9600 9601 9602; do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===HUB-JAPI==="
find ~ /root /usr/local/bin /opt -maxdepth 4 -name "hub-japi.sh" 2>/dev/null | head -5
ls -la ~/hub-japi.sh 2>/dev/null; ls ~/nf-repo/hub-japi.sh 2>/dev/null; which hub-japi.sh 2>/dev/null
for f in $(find ~ -maxdepth 3 -name "hub-japi.sh" 2>/dev/null | head -3); do echo "--- $f ---"; grep -E "8080|JENKINS|BASE|100\." "$f" | head -20; done
echo "===UNIT==="
cd builds/demo95 || exit 9
node test3.mjs > /tmp/nf1492-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf1492-unit.txt
grep -E "passed|failed" /tmp/nf1492-unit.txt | tail -10
