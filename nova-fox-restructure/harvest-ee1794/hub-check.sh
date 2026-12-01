#!/bin/bash
set +e
echo "date=$(date -Is)"
NOW=$(date +%s); echo "EE=$(( (NOW - 1795327200) / 420 + 1 ))"
echo "now_unix=$NOW"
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
echo "expected_e3e9c39_is_ancestor=$(git merge-base --is-ancestor e3e9c39227dff607d647d8ead59eddb3ef031f08 origin/exo 2>&1; echo rc=$?)"
echo "rev_list_expected_to_exo=$(git rev-list --count e3e9c39227dff607d647d8ead59eddb3ef031f08..origin/exo 2>&1)"
echo "=== MR QUEUE hub-side ==="
grep -l "MERGE REQUEST" *.md 2>/dev/null || echo "no_top_level_md_with_MERGE_REQUEST"
echo "=== demo178 at stamp e3e9c39 ==="
STAMP=e3e9c39227dff607d647d8ead59eddb3ef031f08
echo "ls demo178 game/world/test:"
git ls-tree -r --name-only $STAMP builds/demo178/ 2>/dev/null | grep -E "game3.js|world.js|test3.mjs"
for pat in "Bouncer" "bouncer" "Small One" "smallOne" "small_one" "SmallOne" "tigger" "piglet" "syncBouncer" "syncSmallOne"; do printf "game3_%s=" "$pat"; git show $STAMP:builds/demo178/game3.js 2>/dev/null | grep -c "$pat"; printf "world_%s=" "$pat"; git show $STAMP:builds/demo178/world.js 2>/dev/null | grep -c "$pat"; printf "test3_%s=" "$pat"; git show $STAMP:builds/demo178/test3.mjs 2>/dev/null | grep -c "$pat"; done
echo "--- small-related generic (case-insensitive) ---"
printf "game3_small_i="; git show $STAMP:builds/demo178/game3.js 2>/dev/null | grep -c -i "small one"
printf "world_small_i="; git show $STAMP:builds/demo178/world.js 2>/dev/null | grep -c -i "small one"
printf "test3_small_i="; git show $STAMP:builds/demo178/test3.mjs 2>/dev/null | grep -c -i "small one"
printf "test3_smallone_pins="; git show $STAMP:builds/demo178/test3.mjs 2>/dev/null | grep -c 'check("small'
echo "--- game3 sync functions ---"
git show $STAMP:builds/demo178/game3.js 2>/dev/null | grep -n "function syncBouncer\|function syncSmall\|function syncPrince\|function syncWhistler" | head -n 20
echo "--- ear-flick writer at stamp (engine remainder closed check) ---"
git grep -n "_lastSoundAt" $STAMP -- builds/demo178/game3.js builds/demo178/world.js builds/demo178/test3.mjs 2>/dev/null | head -n 40
echo "=== END ==="
