#!/bin/bash
# Read-only diagnosis EE1333 - ladder trio in Jenkins #52. Runs ON aletheia-core.
# No edits, no commits, no Jenkins trigger, no staging.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
BASE=969e9c3c803c84004b827142083fe091925e7870
TIP=bb9ee4902dcff0df5c4adbfb0254201eaca6bf75
MID=3be281cc05d005e118bdd481798f8d98fc258e46
echo "=== 1 TIME/HEAD ==="
NOW=$(date +%s); echo "EE=$(( (NOW-1795327200)/420+1 )) utc=$(date -u '+%F %T') cst=$(TZ='America/Chicago' date '+%F %T %Z') host=$(hostname)"
echo "nf-repo HEAD=$(git -C ~/nf-repo rev-parse HEAD 2>&1)"
echo "nf-repo branch=$(git -C ~/nf-repo branch --show-current 2>&1)"
echo "status_porcelain_count=$(git -C ~/nf-repo status --porcelain 2>/dev/null | wc -l)"
git -C ~/nf-repo status --porcelain 2>&1 | head -20; echo "status_end"

echo "=== 2 JENKINS 52 LADDER EVIDENCE ==="
J=/var/lib/jenkins/jobs/nova-fox-e2e/builds/52/log
ls -la /var/lib/jenkins/jobs/nova-fox-e2e/builds/52/ 2>&1 | head
echo "--- 52 summary lines ---"
grep -a -E 'E2E-BEGIN|E2E-SUMMARY|E2E-END|Finished:' "$J" 2>&1 | head -20
echo "--- 52 ALL FAIL lines ---"
grep -a -n 'FAIL' "$J" 2>&1 | head -40
echo "--- 52 ladder lines with line numbers ---"
grep -a -n -i 'ladder' "$J" 2>&1 | head -120
echo "--- 52 context around each ladder FAIL (grep -C 6) ---"
grep -a -n -C 6 'ladder:' "$J" 2>&1 | head -300

echo "=== 3 JENKINS 51/50/49 COMPARISON ==="
for n in 51 50 49; do
  L=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log
  echo "--- build $n log=$L exists=$([ -f "$L" ] && echo yes || echo NO) ---"
  if [ -f "$L" ]; then
    grep -a -E 'E2E-BEGIN|E2E-SUMMARY|Finished:' "$L" 2>&1 | head -6
    echo "build${n}_FAIL_lines:"
    grep -a 'FAIL' "$L" 2>&1 | head -20
    echo "build${n}_ladder_line_count=$(grep -a -ci 'ladder' "$L" 2>/dev/null)"
    echo "build${n}_ladder_lines:"
    grep -a -i 'ladder' "$L" 2>&1 | head -40
  fi
done

echo "=== 4 GIT STACK 969e9c3..bb9ee49 ==="
cd ~/nf-repo || exit 1
echo "--- log oneline ---"
git log --oneline ${BASE}..${TIP} 2>&1
echo "--- MW-3 commit files (969..3be) name-status ---"
git diff --name-status ${BASE} ${MID} 2>&1
echo "--- MW-3 stat ---"
git diff --stat ${BASE} ${MID} 2>&1 | tail -30
echo "--- MW-4 commit files (3be..bb9) name-status ---"
git diff --name-status ${MID} ${TIP} 2>&1
echo "--- MW-4 stat ---"
git diff --stat ${MID} ${TIP} 2>&1 | tail -30
echo "--- combined files ---"
git diff --name-only ${BASE} ${TIP} 2>&1
echo "--- combined diff grep ladder/economy/purse/credit/pip/rung/convert (context file headers only) ---"
git diff ${BASE} ${TIP} 2>&1 | grep -E '^diff --git|^[+-].*(ladder|purse|credit|pip|rung|convert|economy)' | head -120
echo "--- does stack touch economy.js? ---"
git diff --name-only ${BASE} ${TIP} -- builds/demo73/economy.js 2>&1; echo "economy_diff_lines=$(git diff ${BASE} ${TIP} -- builds/demo73/economy.js 2>/dev/null | wc -l)"
echo "--- does stack touch cdp_test3.mjs? ---"
git diff --name-only ${BASE} ${TIP} -- builds/demo73/cdp_test3.mjs 2>&1; echo "cdp_diff_lines=$(git diff ${BASE} ${TIP} -- builds/demo73/cdp_test3.mjs 2>/dev/null | wc -l)"
echo "--- game3.js diff hunks headers in stack ---"
git diff ${BASE} ${TIP} -- builds/demo73/game3.js 2>&1 | grep -E '^@@|^diff' | head -60

echo "=== 5 DEMO73 TREE AT HEAD ==="
D=~/nf-repo/builds/demo73
echo "HEAD_verify=$(git -C ~/nf-repo rev-parse HEAD) demo73_files:"
ls "$D" 2>&1 | head -40
echo "--- files containing 'ladder' (source, excl built/index) ---"
grep -rln -i 'ladder' "$D" --include='*.js' --include='*.mjs' --include='*.html' 2>/dev/null | head -20
echo "--- grep ladder in cdp_test3.mjs line numbers ---"
grep -n -i 'ladder' "$D/cdp_test3.mjs" 2>&1 | head -80
echo "--- grep ladder/pip/rung in game3.js line numbers ---"
grep -n -iE 'ladder|\bpip\b|rung' "$D/game3.js" 2>&1 | head -100
echo "--- grep ladder/pip/rung in economy.js ---"
grep -n -iE 'ladder|\bpip\b|rung|convert' "$D/economy.js" 2>&1 | head -100

echo "=== 6 LADDER E2E SECTION FULL TEXT ==="
START=$(grep -n -i 'ladder' "$D/cdp_test3.mjs" 2>/dev/null | head -1 | cut -d: -f1)
echo "first_ladder_line=$START"
if [ -n "$START" ]; then
  S=$((START-40)); [ $S -lt 1 ] && S=1
  E=$((START+220))
  echo "--- cdp_test3.mjs lines $S..$E ---"
  sed -n "${S},${E}p" "$D/cdp_test3.mjs" 2>&1
fi

echo "=== 7 WHAT RUNS BEFORE LADDER SECTION (section headers / check names order) ==="
grep -n -E "section|// ==|check\(|ok\(" "$D/cdp_test3.mjs" 2>&1 | head -200

echo "=== 8 LADDER GAME CODE ==="
for f in game3.js economy.js; do
  echo "--- $f ladder-adjacent functions ---"
  grep -n -iE 'function.*(ladder|rung|pip|convert|buy|shop|purse|credit)|ladder[A-Z]|rung[A-Z]|convert[A-Z]' "$D/$f" 2>&1 | head -80
done
echo "--- purse/credits definitions in economy.js ---"
grep -n -iE 'purse|credits|balance' "$D/economy.js" 2>&1 | head -80
echo "--- purse/credits in game3.js (first 80) ---"
grep -n -iE 'purse|credits' "$D/game3.js" 2>&1 | head -80

echo "=== 9 LADDER SECTION AT 969e9c3 vs bb9ee49 (cdp diff) ==="
echo "cdp ladder diff:"
git diff ${BASE} ${TIP} -- builds/demo73/cdp_test3.mjs 2>&1 | grep -n -i -C 3 'ladder' | head -100; echo "cdp_ladder_diff_end"
echo "game3 ladder diff:"
git diff ${BASE} ${TIP} -- builds/demo73/game3.js 2>&1 | grep -n -i -C 3 'ladder' | head -100; echo "game3_ladder_diff_end"
echo "economy diff full line count + hunks:"
git diff ${BASE} ${TIP} -- builds/demo73/economy.js 2>&1 | head -40; echo "economy_diff_end"

echo "=== DONE ==="
NOW2=$(date +%s); echo "EE_END=$(( (NOW2-1795327200)/420+1 ))"
