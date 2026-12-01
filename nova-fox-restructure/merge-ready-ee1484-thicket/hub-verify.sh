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
echo "expected_head=07965ff7449bb439004b035b0ac3e3a350223a30"
echo "expected_build=1593c00eb9c474118cd02548f9a33f8093adb7d7"
echo "expected_base=bbd9f323ef4240afae909982fa662651f3235e8e"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -40
echo "demo94_present:"; ls -d builds/demo94 2>&1
echo "index_sha=$(sha256sum builds/demo94/index.html | cut -d' ' -f1)"
echo "expected_index_sha=324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846"
echo "stamp_count_NF_SHIP_EE1477=$(grep -o 'NF_SHIP_EE:1477' builds/demo94/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo94/index.html | head -5
echo "===REBASE-NEEDED top-level md==="
python3 -c "
import glob
total=0
for f in sorted(glob.glob('*.md')):
    try:
        c=open(f,errors='ignore').read().count('REBASE-NEEDED')
    except Exception:
        c=0
    if c: print(f, c)
    total+=c
print('REBASE_NEEDED_TOTAL_TOPLEVEL_MD', total)
"
echo "===COMMITS base..head==="
git log --oneline bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30
git log --format='%H %s' bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30
echo "===DIFF STAT==="
git diff --stat bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30
echo "===DIFF NAME LIST==="
git diff --name-only bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30
echo "===DIFF NAME STATUS==="
git diff --name-status bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30
echo "===OUTSIDE demo94==="
git diff --name-only bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30 | grep -v '^builds/demo94/' ; echo "outside_grep_exit=$?"
echo "===UNIT RERUN==="
cd builds/demo94 || exit 9
node test3.mjs > /tmp/nf1484-unit.txt 2>&1; echo "unit_exit=$?"
tail -30 /tmp/nf1484-unit.txt
grep -E "passed|failed" /tmp/nf1484-unit.txt | tail -10
echo "UNIT_FULL_LINES=$(wc -l < /tmp/nf1484-unit.txt)"
