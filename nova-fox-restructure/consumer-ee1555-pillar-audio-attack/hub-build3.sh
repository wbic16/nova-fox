#!/bin/bash
set +e
echo "=== CONSUMER EE1555 AUDIO SOURCE LANDING + REBUILD START ==="
WT=~/nf-consumer-ee1555
cd "$WT" || exit 1
echo "--- repo-level audio diff: HEAD tree vs audio worktree ---"
diff -rq audio ~/nf-ee1551-audio/audio 2>&1 | head -10
(cd ~/nf-ee1551-audio && find audio -type f | while read -r rel; do
   if ! cmp -s ~/nf-ee1551-audio/$rel "$WT/$rel" 2>/dev/null; then cp ~/nf-ee1551-audio/$rel "$WT/$rel"; echo "audio_src_copied $rel"; fi
 done)
diff -rq audio ~/nf-ee1551-audio/audio 2>&1 | head -5; echo "audio_diff_after_done"
git status --porcelain -- audio | head -10
echo "--- REBUILD demo105 ---"
cd builds/demo105 || exit 1
python3 build3.py --lite > /tmp/build105c.log 2>&1; echo "build_exit=$?"
tail -12 /tmp/build105c.log
grep -i -E "narration:|NOT FOUND" /tmp/build105c.log | head -5
ls -la index.html lite.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "ATTACK_ANIM_SCALE" index.html _built_module3.mjs
grep -c "BEAT-wash" index.html; grep -c "BEAT-sandmelt" index.html
sha256sum index.html lite.html
echo "--- UNIT rebuilt demo105 ---"
node test3.mjs > /tmp/unit-ee1555c.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1555c.log | tail -4
cd "$WT"; echo "wt_status_count=$(git status --porcelain | wc -l)"; git status --porcelain | grep -v 'builds/demo105' | head -10
echo "=== BUILD3 DONE ==="
