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
echo "expected_0736983_is_ancestor=$(git merge-base --is-ancestor 07369836a7a2ccac2c01de9a1aa102662d1c3018 origin/exo 2>&1; echo rc=$?)"
echo "rev_list_expected_to_exo=$(git rev-list --count 07369836a7a2ccac2c01de9a1aa102662d1c3018..origin/exo 2>&1)"
echo "=== MR QUEUE hub-side ==="
grep -l "MERGE REQUEST" *.md 2>/dev/null || echo "no_top_level_md_with_MERGE_REQUEST"
echo "=== demo174 / builds listing ==="
ls builds/ 2>/dev/null | tail -20
ls -d builds/demo174 2>/dev/null && echo demo174_present || echo demo174_absent_in_nf_repo
echo "=== _lastSoundAt in exo tree (stamp commit) ==="
git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:builds/demo174/game3.js 2>/dev/null | grep -n "_lastSoundAt\|syncPrince\|lastSound" | head -n 80
echo "--- count _lastSoundAt in game3.js at stamp ---"
git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:builds/demo174/game3.js 2>/dev/null | grep -c "_lastSoundAt"
echo "--- all files in demo174 at stamp containing _lastSoundAt ---"
for f in $(git ls-tree -r --name-only 07369836a7a2ccac2c01de9a1aa102662d1c3018 builds/demo174/ 2>/dev/null); do c=$(git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:$f 2>/dev/null | grep -c "_lastSoundAt"); if [ "$c" != "0" ]; then echo "$f $c"; fi; done
echo "=== sound systems in demo174 game3.js / world etc ==="
for f in builds/demo174/game3.js builds/demo174/world.js builds/demo174/audio.js builds/demo174/sound.js; do echo "--- $f exists? $(git cat-file -e 07369836a7a2ccac2c01de9a1aa102662d1c3018:$f 2>/dev/null && echo yes || echo no)"; done
git ls-tree -r --name-only 07369836a7a2ccac2c01de9a1aa102662d1c3018 builds/demo174/ 2>/dev/null | head -n 100
echo "--- grep sound/audio identifiers in game3.js at stamp (counts) ---"
for pat in "playSound" "AudioContext" "webkitAudio" "branchSnap" "branch-snap" "snapSound" "_lastSound" "soundAt" "playSnap" "whistle" "audio" "Sound"; do printf "%s=" "$pat"; git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:builds/demo174/game3.js 2>/dev/null | grep -c "$pat"; done
echo "--- lines around syncPrince / ear ---"
git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:builds/demo174/game3.js 2>/dev/null | grep -n "syncPrince\|earFlick\|ear.*flick\|_ear\|PRINCE" | head -n 100
echo "--- test3 prince ear pins ---"
git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:builds/demo174/test3.mjs 2>/dev/null | grep -n "_lastSoundAt\|earFlick\|prince:" | head -n 100
echo "=== classifyStroke seam check at stamp ==="
git show 07369836a7a2ccac2c01de9a1aa102662d1c3018:builds/demo174/game3.js 2>/dev/null | grep -n "classifyStroke\|firstDir" | head -n 40
echo "=== END ==="
