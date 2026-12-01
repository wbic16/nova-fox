#!/bin/bash
set +e
echo "=== CONSUMER EE1555 COMBINED BUILD demo105 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
BASE=2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b
AUDIO=17256c9be6a85ff90c3555e73a642e07ef8d30ac
ATTACK=6465f79f0099f0b86e782dd47724a0fe27614acd
WT=~/nf-consumer-ee1555
cd ~/nf-repo || exit 1
git fetch origin exo ee1551-audio-cues ee1551-attack-anim 2>&1 | tail -2
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1555 2>&1; fi
git worktree add -b consumer-ee1555 "$WT" $BASE 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD)"
if [ -e builds/demo105 ]; then echo "DEMO105_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo103 builds/demo105; echo "cp_exit=$?"
echo "--- AUDIO delta apply (game3.js world.js test3.mjs build3.py) ---"
git diff $BASE $AUDIO -- builds/demo104/game3.js builds/demo104/world.js builds/demo104/test3.mjs builds/demo104/build3.py | sed 's|builds/demo104/|builds/demo105/|g' > /tmp/audio-ee1555.patch
wc -l /tmp/audio-ee1555.patch
git apply --check /tmp/audio-ee1555.patch 2>&1; echo "audio_check_exit=$?"
git apply /tmp/audio-ee1555.patch 2>&1; echo "audio_apply_exit=$?"
echo "--- AUDIO new asset files ---"
git diff --name-only --diff-filter=A $BASE $AUDIO -- builds/demo104/audio builds/demo104/MANIFEST.md > /tmp/audio-new-files.txt
cat /tmp/audio-new-files.txt
while IFS= read -r f; do
  nf=$(echo "$f" | sed 's|builds/demo104/|builds/demo105/|')
  mkdir -p "$(dirname "$nf")"
  git show "$AUDIO:$f" > "$nf" 2>/dev/null; echo "copied $nf exit=$?"
done < /tmp/audio-new-files.txt
echo "--- AUDIO modified MANIFEST check ---"
git diff --name-only $BASE $AUDIO -- builds/demo104 | grep -i manifest
ls builds/demo105/audio/narration-audio-joy/ | head -20
echo "--- ATTACK delta apply (game3.js test3.mjs) ---"
git diff $BASE $ATTACK -- builds/demo104/game3.js builds/demo104/test3.mjs | sed 's|builds/demo104/|builds/demo105/|g' > /tmp/attack-ee1555.patch
wc -l /tmp/attack-ee1555.patch
git apply --check /tmp/attack-ee1555.patch 2>&1; echo "attack_check_exit=$?"
git apply /tmp/attack-ee1555.patch 2>&1; echo "attack_apply_exit=$?"
echo "--- verify markers ---"
grep -c "ATTACK_ANIM_SCALE" builds/demo105/game3.js
grep -o "ATTACK_ANIM_SCALE = [0-9.]*" builds/demo105/game3.js | head -2
grep -c "wash your hands" builds/demo105/game3.js builds/demo105/world.js builds/demo105/test3.mjs 2>/dev/null
grep -c "you made sand melt" builds/demo105/game3.js builds/demo105/world.js builds/demo105/test3.mjs 2>/dev/null
git status --porcelain -- builds/demo105 | grep -v '^?? builds/demo105' | head; echo "tracked_changes_in_demo105=$(git status --porcelain -- builds/demo105 | wc -l)"
echo "--- BUILD demo105 (build3.py --lite, per EE1553 audio approach) ---"
cd builds/demo105 || exit 1
python3 build3.py --lite > /tmp/build105.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/build105.log
grep -i -E "narration|NOT FOUND" /tmp/build105.log | head -10
ls -la index.html lite.html 2>/dev/null
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "--- UNIT on combined demo105 ---"
node test3.mjs > /tmp/unit-ee1555.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1555.log | tail -5; tail -3 /tmp/unit-ee1555.log
echo "=== BUILD DONE ==="
