#!/bin/bash
set +e
echo "=== CONSUMER EE1563 FGAME87 BUILD demo108 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
HEAD0=5636c505d12d21b0c5cba785d692f0c14529dbb4
BASE=2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b
HUM=ebe0ef45d4e58e3be7cb693d0ce72f09caf4da3a
WT=~/nf-consumer-ee1563
cd ~/nf-repo || exit 1
git fetch origin exo ee1555-hum-cue 2>&1 | tail -2
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1563 2>&1; fi
git worktree add -b consumer-ee1563 "$WT" $HEAD0 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD)"
if [ -e builds/demo108 ]; then echo "DEMO108_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo107 builds/demo108; echo "cp_exit=$?"
echo "--- pre-check: hand-file diffs demo103(base) vs hum demo106 ---"
mkdir -p /tmp/hum87 /tmp/base103
for f in game3.js world.js test3.mjs build3.py; do
  git show $BASE:builds/demo103/$f > /tmp/base103/$f 2>/dev/null; echo "base_$f exit=$? bytes=$(wc -c < /tmp/base103/$f)"
  git show $HUM:builds/demo106/$f > /tmp/hum87/$f 2>/dev/null; echo "hum_$f exit=$? bytes=$(wc -c < /tmp/hum87/$f)"
  echo "$f: base_vs_hum_diff_lines=$(diff /tmp/base103/$f /tmp/hum87/$f | wc -l) current108_vs_base_diff_lines=$(diff builds/demo108/$f /tmp/base103/$f | wc -l)"
done
echo "--- other differing files demo103 vs hum demo106 (excl built outputs/assets) ---"
HUMWT=~/nf-ee1555-hum
diff -rq builds/demo103 $HUMWT/builds/demo106 2>/dev/null | grep -v -E 'index.html|_built_module3.mjs|lite.html|/assets/' | head -30
echo "--- repo-root audio diff: consumer WT vs hum worktree ---"
diff -rq audio $HUMWT/audio 2>&1 | head -10
echo "--- MERGE hum hand files (three-way, base=demo103) ---"
CONFLICT=0
for f in game3.js world.js test3.mjs build3.py; do
  git merge-file -p --diff3 builds/demo108/$f /tmp/base103/$f /tmp/hum87/$f > /tmp/mf-out-87.js 2>/tmp/mf-err-87.txt; ec=$?
  echo "merge_hum_$f exit=$ec conflicts=$(grep -c '<<<<<<<' /tmp/mf-out-87.js)"
  if [ $ec -eq 0 ]; then cp /tmp/mf-out-87.js builds/demo108/$f; else echo "HUM_CONFLICT_$f"; cat /tmp/mf-err-87.txt; CONFLICT=1; fi
done
echo "CONFLICT_FLAG=$CONFLICT"
if [ "$CONFLICT" = "1" ]; then echo "STOP_CONFLICT_NO_FORCE"; echo "=== BUILD ABORTED (conflict) ==="; exit 1; fi
echo "--- tree-level audio/other files differing demo103 vs hum demo106 under audio/ ---"
if [ -d "$HUMWT/builds/demo106/audio" ]; then
  (cd $HUMWT/builds/demo106 && find audio -type f | while read -r rel; do
     if ! cmp -s "$HUMWT/builds/demo106/$rel" "$WT/builds/demo103/$rel" 2>/dev/null; then mkdir -p "$WT/builds/demo108/$(dirname $rel)"; cp "$HUMWT/builds/demo106/$rel" "$WT/builds/demo108/$rel"; echo "tree_asset_copied $rel"; fi
   done)
else echo "no tree-level audio dir in demo106"; fi
echo "--- land repo-root audio sources from hum worktree ---"
(cd $HUMWT && find audio -type f | while read -r rel; do
   if ! cmp -s "$HUMWT/$rel" "$WT/$rel" 2>/dev/null; then mkdir -p "$WT/$(dirname $rel)"; cp "$HUMWT/$rel" "$WT/$rel"; echo "audio_src_copied $rel"; fi
 done)
diff -rq audio $HUMWT/audio 2>&1 | head -5; echo "audio_diff_after_done"
ls -la audio/narration-audio-joy/beat-dance.mp3 2>/dev/null
grep -n "beat-dance" audio/narration-audio-joy/MANIFEST.md 2>/dev/null | head -3
git status --porcelain -- audio | head -10
echo "--- verify markers ---"
grep -c "BEAT-dance" builds/demo108/game3.js builds/demo108/world.js builds/demo108/test3.mjs builds/demo108/build3.py
grep -c "HUM_ROOT_HZ" builds/demo108/world.js builds/demo108/game3.js
grep -c "humNoteHz" builds/demo108/world.js
grep -o "NF_SHIP_EE:[0-9]*" builds/demo108/game3.js | sort | uniq -c
grep -n "BEAT-dance" builds/demo108/build3.py | head -3
node --check builds/demo108/game3.js && echo "game3_check_ok"
node --check builds/demo108/world.js && echo "world_check_ok"
echo "--- BUILD demo108 (build3.py --lite) ---"
cd builds/demo108 || exit 1
python3 build3.py --lite > /tmp/build108.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/build108.log
grep -i -E "narration:|NOT FOUND" /tmp/build108.log | head -10
ls -la index.html lite.html 2>/dev/null
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "BEAT-dance" index.html
sha256sum index.html lite.html
echo "--- UNIT on merged demo108 ---"
node test3.mjs > /tmp/unit-ee1563.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1563.log | tail -5; tail -3 /tmp/unit-ee1563.log
cd "$WT"; echo "wt_status_count=$(git status --porcelain | wc -l)"; git status --porcelain | grep -v 'builds/demo108' | head -10
echo "=== BUILD DONE ==="
