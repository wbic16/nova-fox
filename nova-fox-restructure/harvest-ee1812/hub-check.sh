#!/bin/bash
set +e
echo "date=$(date -Is)"
NOW=$(date +%s); echo "EE=$(( (NOW - 1795327200) / 420 + 1 ))"; echo "now_unix=$NOW"
cd ~/nf-repo || { echo "ERROR cd failed"; exit 1; }
echo "pwd=$(pwd)"
echo "=== REBASE-NEEDED top-level *.md ==="; ls *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null; echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== EXO HEAD ==="; git fetch origin 2>&1 | tail -5
echo "origin_exo=$(git rev-parse origin/exo 2>&1)"; echo "lsremote_exo=$(git ls-remote origin exo 2>&1)"; echo "head=$(git rev-parse HEAD 2>&1)"; echo "head_subject_exo=$(git log -1 --format=%s origin/exo 2>&1)"
echo "expected_24dca11_is_ancestor_rc:"; git merge-base --is-ancestor 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a origin/exo; echo rc=$?
echo "rev_list_expected_to_exo=$(git rev-list --count 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a..origin/exo 2>&1)"
echo "=== MR QUEUE ==="; grep -l "MERGE REQUEST" *.md 2>/dev/null || echo "no_top_level_md_with_MERGE_REQUEST"
echo "=== demo180 at stamp 24dca11 ==="; STAMP=24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
git ls-tree -r --name-only $STAMP builds/demo180/ 2>/dev/null | grep -E "game3.js|world.js|test3.mjs"
for pat in "smallone" "Small One" "smallOne" "syncSmallOne" "bouncer" "Bouncer"; do printf "game3_%s=" "$pat"; git show $STAMP:builds/demo180/game3.js 2>/dev/null | grep -c "$pat"; printf "world_%s=" "$pat"; git show $STAMP:builds/demo180/world.js 2>/dev/null | grep -c "$pat"; printf "test3_%s=" "$pat"; git show $STAMP:builds/demo180/test3.mjs 2>/dev/null | grep -c "$pat"; done
printf "test3_smallone_pins="; git show $STAMP:builds/demo180/test3.mjs 2>/dev/null | grep -c 'check("small'
git show $STAMP:builds/demo180/game3.js 2>/dev/null | grep -n "function syncSmallOne\|function syncBouncer" | head
echo "=== END ==="
