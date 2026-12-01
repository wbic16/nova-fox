#!/bin/bash
set +e
echo "date=$(date -Is)"
NOW=$(date +%s); echo "EE=$(( (NOW - 1795327200) / 420 + 1 ))"
cd ~/nf-repo || { echo "ERROR: cd ~/nf-repo failed"; exit 1; }
echo "pwd=$(pwd)"
echo "=== REBASE-NEEDED top-level *.md ==="
ls *.md 2>/dev/null
echo "per_file:"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== EXO HEAD ==="
git fetch origin 2>&1 | tail -5
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_exo=$(git ls-remote origin exo 2>&1)"
echo "head=$(git rev-parse HEAD 2>&1)"
echo "head_subject_exo=$(git log -1 --format=%s origin/exo 2>&1)"
echo "expected_4d88d85_is_ancestor=$(git merge-base --is-ancestor 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c origin/exo 2>&1; echo rc=$?)"
echo "rev_list_expected_to_exo=$(git rev-list --count 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c..origin/exo 2>&1)"
echo "=== MR QUEUE hub-side ==="
grep -l "MERGE REQUEST" *.md 2>/dev/null || echo "no_top_level_md_with_MERGE_REQUEST"
echo "=== demo176 builds listing ==="
ls builds/ 2>/dev/null | tail -20
echo "=== subspace kinds at stamp 4d88d85 ==="
STAMP=4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c
echo "ls demo176:"
git ls-tree -r --name-only $STAMP builds/demo176/ 2>/dev/null | head -n 60
for pat in "Bouncer" "Small One" "bouncer" "smallOne" "small_one" "subspace" "tigger" "piglet"; do printf "game3_%s=" "$pat"; git show $STAMP:builds/demo176/game3.js 2>/dev/null | grep -c "$pat"; printf "world_%s=" "$pat"; git show $STAMP:builds/demo176/world.js 2>/dev/null | grep -c "$pat"; done
echo "--- monster kind ids in world.js at stamp ---"
git show $STAMP:builds/demo176/world.js 2>/dev/null | grep -n "MONSTER_KINDS\|kind.*id\|'flicker'\|'guardian'\|'glimmer'\|'pillar'\|'mesa'" | head -n 80
echo "--- grep kind definitions ---"
git show $STAMP:builds/demo176/world.js 2>/dev/null | grep -n "flicker\|guardian\|glimmer\|pillar\|mesa" | head -n 100
echo "--- game3 sync functions ---"
git show $STAMP:builds/demo176/game3.js 2>/dev/null | grep -n "function sync\|syncWhistler\|syncCaptain\|syncHoney\|syncLongEars\|syncPrince" | head -n 60
echo "--- test3 subspace/bouncer pins ---"
git show $STAMP:builds/demo176/test3.mjs 2>/dev/null | grep -n -i "bouncer\|small one\|subspace" | head -n 40
echo "count_test3_subspace=$(git show $STAMP:builds/demo176/test3.mjs 2>/dev/null | grep -c -i subspace)"
echo "=== END ==="
