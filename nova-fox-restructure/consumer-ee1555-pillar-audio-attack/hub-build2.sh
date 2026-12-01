#!/bin/bash
set +e
echo "=== CONSUMER EE1555 COMBINED BUILD v2 (merge-file) START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
WT=~/nf-consumer-ee1555
AUD=~/nf-ee1551-audio/builds/demo104
ATK=~/nf-ee1551-attack/builds/demo104
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status=$(git status --porcelain | wc -l)"
rm -rf builds/demo105; echo "rm_exit=$?"
cp -a builds/demo103 builds/demo105; echo "cp_exit=$?"
echo "--- pre-check: hand-file diffs demo103 vs audio demo104 ---"
for f in game3.js world.js test3.mjs build3.py; do echo "$f: audio_diff_lines=$(diff builds/demo103/$f $AUD/$f | wc -l) attack_diff_lines=$(diff builds/demo103/$f $ATK/$f 2>/dev/null | wc -l)"; done
echo "--- audio-dir diff (demo103 vs audio demo104) ---"
diff -rq builds/demo103/audio $AUD/audio 2>&1 | head -20
diff -rq builds/demo103 $AUD --exclude=index.html --exclude=_built_module3.mjs --exclude=lite.html --exclude=assets 2>/dev/null | grep -v -E 'game3.js|world.js|test3.mjs|build3.py' | head -20
echo "--- MERGE audio hand files (base=demo103) ---"
for f in game3.js world.js test3.mjs build3.py; do
  cp builds/demo105/$f /tmp/mf-current.js
  git merge-file -p --diff3 builds/demo105/$f builds/demo103/$f $AUD/$f > /tmp/mf-out.js 2>/tmp/mf-err.txt; ec=$?
  echo "merge_audio_$f exit=$ec conflicts=$(grep -c '<<<<<<<' /tmp/mf-out.js)"
  if [ $ec -eq 0 ]; then cp /tmp/mf-out.js builds/demo105/$f; else echo "AUDIO_CONFLICT_$f"; cat /tmp/mf-err.txt; fi
done
echo "--- MERGE attack hand files ---"
for f in game3.js test3.mjs; do
  git merge-file -p --diff3 builds/demo105/$f builds/demo103/$f $ATK/$f > /tmp/mf-out2.js 2>/tmp/mf-err2.txt; ec=$?
  echo "merge_attack_$f exit=$ec conflicts=$(grep -c '<<<<<<<' /tmp/mf-out2.js)"
  if [ $ec -eq 0 ]; then cp /tmp/mf-out2.js builds/demo105/$f; else echo "ATTACK_CONFLICT_$f"; cat /tmp/mf-err2.txt; fi
done
echo "--- copy audio assets (files differing/new under audio/) ---"
if [ -d "$AUD/audio" ]; then
  (cd $AUD && find audio -type f | while read -r rel; do
     if ! cmp -s "$AUD/$rel" "$WT/builds/demo103/$rel" 2>/dev/null; then mkdir -p "$WT/builds/demo105/$(dirname $rel)"; cp "$AUD/$rel" "$WT/builds/demo105/$rel"; echo "asset_copied $rel"; fi
   done)
fi
echo "--- any other differing files audio vs demo103 (excluding built outputs/assets) ---"
diff -rq builds/demo103 $AUD 2>/dev/null | grep -v -E 'index.html|_built_module3.mjs|lite.html|/assets/' | head -20
echo "--- verify markers ---"
grep -c "ATTACK_ANIM_SCALE" builds/demo105/game3.js
grep -o "ATTACK_ANIM_SCALE = [0-9.]*" builds/demo105/game3.js | head -2
grep -c "wash your hands" builds/demo105/game3.js builds/demo105/world.js builds/demo105/test3.mjs
grep -c "you made sand melt" builds/demo105/game3.js builds/demo105/world.js builds/demo105/test3.mjs
ls builds/demo105/audio/narration-audio-joy/ 2>/dev/null | tail -6
node --check builds/demo105/game3.js && echo "game3_check_ok"
node --check builds/demo105/world.js && echo "world_check_ok"
echo "--- BUILD demo105 ---"
cd builds/demo105 || exit 1
python3 build3.py --lite > /tmp/build105b.log 2>&1; echo "build_exit=$?"
tail -12 /tmp/build105b.log
grep -i -E "narration:|NOT FOUND" /tmp/build105b.log | head -5
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "ATTACK_ANIM_SCALE" index.html _built_module3.mjs 2>/dev/null
echo "--- UNIT combined demo105 ---"
node test3.mjs > /tmp/unit-ee1555b.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1555b.log | tail -4
echo "=== BUILD v2 DONE ==="
