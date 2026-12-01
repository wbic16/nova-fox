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
echo "expected_head=07965ff7449bb439004b035b0ac3e3a350223a30"
echo "expected_parent_build=1593c00"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -30
echo "demo94_present:"; ls -d builds/demo94 2>&1
echo "index_sha=$(sha256sum builds/demo94/index.html | cut -d' ' -f1)"
echo "expected_index_sha=324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846"
echo "stamp_count_NF_SHIP_EE1477=$(grep -o 'NF_SHIP_EE:1477' builds/demo94/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo94/index.html | head -5
echo "===REBASE-NEEDED top-level md==="
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "rebase_total=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "rebase_grep_count_all=$(grep -r --include='*.md' -c "REBASE-NEEDED" . --max-depth=1 2>/dev/null | cat)"
# simpler total across top-level *.md occurrences
python3 -c "
import glob
total=0
for f in sorted(glob.glob('*.md')):
    try:
        c=open(f,errors='ignore').read().count('REBASE-NEEDED')
    except Exception as e:
        c=0
    if c: print(f, c)
    total+=c
print('REBASE_NEEDED_TOTAL_TOPLEVEL_MD', total)
"
echo "===PORT CHECK 9587-9595==="
for p in 9587 9588 9589 9590 9591 9592 9593 9594 9595; do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo94 || exit 9
node test3.mjs > /tmp/nf1483-unit.txt 2>&1; echo "unit_exit=$?"
cat /tmp/nf1483-unit.txt > /tmp/nf1483-unit-full.txt
tail -30 /tmp/nf1483-unit.txt
grep -E "passed|failed" /tmp/nf1483-unit.txt | tail -10
echo "UNIT_FULL_LINES=$(wc -l < /tmp/nf1483-unit.txt)"
