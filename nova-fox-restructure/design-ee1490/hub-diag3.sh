#!/bin/sh
set +e
cd "$HOME/nf-repo" || exit 1
echo "=== repo root ls ==="
ls -la | head -n 60
echo "=== audio narration ==="
ls -ld audio audio/narration-audio-joy audio/music media media/video 2>&1
echo "--- narration dir listing + count + total size ---"
ls audio/narration-audio-joy 2>&1 | head -n 80
echo "count=$(ls audio/narration-audio-joy 2>/dev/null | wc -l)"
du -sh audio/narration-audio-joy audio/music media/video 2>&1
du -sb audio/narration-audio-joy audio/music media/video 2>&1
echo "--- narration files sizes ---"
ls -l audio/narration-audio-joy 2>&1 | head -n 60
echo "--- MANIFEST ---"
ls -l audio/narration-audio-joy/MANIFEST.md 2>&1; head -n 40 audio/narration-audio-joy/MANIFEST.md 2>&1
echo "--- music ---"
ls -l audio/music 2>&1 | head -n 40
echo "--- video ---"
ls -lh media/video 2>&1
echo "=== git tracked? ==="
git ls-files audio/narration-audio-joy | head -n 20; echo "tracked_narration=$(git ls-files audio/narration-audio-joy | wc -l)"
git ls-files audio/music | head; echo "tracked_music=$(git ls-files audio/music | wc -l)"
git ls-files media/video | head; echo "tracked_video=$(git ls-files media/video | wc -l)"
echo "=== demo94 test classify/stroke/gesture ==="
cd builds/demo94 || exit 1
grep -n "classifyStroke\|classify\|stroke" test3.mjs | head -n 120
echo "--- gesture/triangle/circle test names ---"
grep -n "triangle\|circle drawn\|gesture:" test3.mjs | head -n 160
echo "--- cdp gesture/triangle ---"
grep -n "triangle\|classifyStroke\|gesture" cdp_test3.mjs | head -n 120
