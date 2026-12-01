#!/bin/bash
set +e
echo "=== CONSUMER EE1563 FGAME87 BUILD v2 (merge-file + union resolution) START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
HEAD0=5636c505d12d21b0c5cba785d692f0c14529dbb4
BASE=2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b
HUM=ebe0ef45d4e58e3be7cb693d0ce72f09caf4da3a
WT=~/nf-consumer-ee1563
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD)"
echo "--- repo-level delta files of hum commit (outside builds/demo106) ---"
git diff --name-only $BASE $HUM | grep -v '^builds/demo106/' ; echo "repo_delta_list_done"
echo "--- fresh demo108 copy ---"
rm -rf builds/demo108; echo "rm_exit=$?"
cp -a builds/demo107 builds/demo108; echo "cp_exit=$?"
cat > /tmp/resolve87.py <<'PYEOF'
import sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src).read().split('\n')
out = []; i = 0; blocks = 0
while i < len(lines):
    if lines[i].startswith('<<<<<<<'):
        blocks += 1; cur = []; oth = []; sec = 'cur'; i += 1
        while i < len(lines) and not lines[i].startswith('>>>>>>>'):
            if lines[i].startswith('|||||||'): sec = 'base'
            elif lines[i].startswith('======='): sec = 'oth'
            elif sec == 'cur': cur.append(lines[i])
            elif sec == 'oth': oth.append(lines[i])
            i += 1
        i += 1
        if len(cur) == 1 and len(oth) == 1:
            indent = cur[0][:len(cur[0]) - len(cur[0].lstrip())]
            ct = [t.strip() for t in cur[0].strip().rstrip(',').split(',') if t.strip()]
            ot = [t.strip() for t in oth[0].strip().rstrip(',').split(',') if t.strip()]
            merged = ct + [t for t in ot if t not in ct]
            out.append(indent + ', '.join(merged) + ',')
            print(f"block{blocks}: single-line token union ({len(ct)}+{len(ot)}->{len(merged)})")
        else:
            out.extend(cur); out.extend(oth)
            print(f"block{blocks}: multi-line union (cur {len(cur)} lines + oth {len(oth)} lines)")
    else:
        out.append(lines[i]); i += 1
open(dst, 'w').write('\n'.join(out))
print(f"resolved_blocks={blocks}")
PYEOF
echo "--- MERGE + RESOLVE hum hand files (base=demo103) ---"
for f in game3.js world.js test3.mjs build3.py; do
  git merge-file -p --diff3 builds/demo108/$f /tmp/base103/$f /tmp/hum87/$f > /tmp/mrg-$f.out 2>/tmp/mrg-$f.err; ec=$?
  echo "merge_$f exit=$ec raw_conflicts=$(grep -c '<<<<<<<' /tmp/mrg-$f.out)"
  python3 /tmp/resolve87.py /tmp/mrg-$f.out /tmp/res-$f.out
  echo "res_$f markers_left=$(grep -c -E '^(<<<<<<<|=======|>>>>>>>|\|\|\|\|\|\|\|)' /tmp/res-$f.out)"
  cp /tmp/res-$f.out builds/demo108/$f; echo "copied_$f exit=$?"
done
echo "--- land repo-root audio: beat-dance.mp3 (new) + MANIFEST.md (three-way) ---"
git show $HUM:audio/narration-audio-joy/beat-dance.mp3 > audio/narration-audio-joy/beat-dance.mp3 2>/dev/null; echo "mp3_exit=$? bytes=$(wc -c < audio/narration-audio-joy/beat-dance.mp3)"
sha256sum audio/narration-audio-joy/beat-dance.mp3
git show $BASE:audio/narration-audio-joy/MANIFEST.md > /tmp/base103/MANIFEST.md 2>/dev/null; echo "base_manifest_exit=$?"
git show $HUM:audio/narration-audio-joy/MANIFEST.md > /tmp/hum87/MANIFEST.md 2>/dev/null; echo "hum_manifest_exit=$?"
cp audio/narration-audio-joy/MANIFEST.md /tmp/cur-MANIFEST.md
git merge-file -p --diff3 /tmp/cur-MANIFEST.md /tmp/base103/MANIFEST.md /tmp/hum87/MANIFEST.md > /tmp/mrg-MANIFEST.out 2>/tmp/mrg-MANIFEST.err; mec=$?
echo "merge_MANIFEST exit=$mec conflicts=$(grep -c '<<<<<<<' /tmp/mrg-MANIFEST.out)"
if [ $mec -eq 0 ]; then cp /tmp/mrg-MANIFEST.out audio/narration-audio-joy/MANIFEST.md; echo "manifest_clean_copied"; else echo "MANIFEST_CONFLICT — hunks:"; awk '/^<<<<<<</{s=1} s{print} /^>>>>>>>/{s=0}' /tmp/mrg-MANIFEST.out | head -40; echo "STOP_MANIFEST_CONFLICT"; exit 1; fi
grep -c "beat-dance" audio/narration-audio-joy/MANIFEST.md; grep -c "beat-wash" audio/narration-audio-joy/MANIFEST.md; grep -c "beat-sandmelt" audio/narration-audio-joy/MANIFEST.md
git status --porcelain -- audio
echo "--- verify markers ---"
grep -c "BEAT-dance" builds/demo108/game3.js builds/demo108/test3.mjs builds/demo108/build3.py
grep -c "BEAT-wash" builds/demo108/game3.js; grep -c "BEAT-sandmelt" builds/demo108/game3.js
grep -c "HUM_ROOT_HZ" builds/demo108/world.js builds/demo108/game3.js builds/demo108/test3.mjs
grep -c "ATTACK_ANIM_SCALE" builds/demo108/game3.js
grep -o "NF_SHIP_EE:[0-9]*" builds/demo108/game3.js | sort | uniq -c
grep -n "EXPECTED_BEATS" builds/demo108/build3.py | head -2
sed -n '85,95p' builds/demo108/build3.py
node --check builds/demo108/game3.js && echo "game3_check_ok"
node --check builds/demo108/world.js && echo "world_check_ok"
echo "--- BUILD demo108 (build3.py --lite) ---"
cd builds/demo108 || exit 1
python3 build3.py --lite > /tmp/build108b.log 2>&1; echo "build_exit=$?"
tail -25 /tmp/build108b.log
grep -i -E "narration:|NOT FOUND" /tmp/build108b.log | head -10
ls -la index.html lite.html 2>/dev/null
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "BEAT-dance" index.html
sha256sum index.html lite.html
echo "--- UNIT on merged demo108 ---"
node test3.mjs > /tmp/unit-ee1563b.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1563b.log | tail -5; tail -3 /tmp/unit-ee1563b.log
cd "$WT"; echo "wt_status_count=$(git status --porcelain | wc -l)"; git status --porcelain | grep -v 'builds/demo108' | head -10
echo "=== BUILD v2 DONE ==="
