#!/bin/bash
set +e
echo "=== DIAG4 SLOPE START ==="
cd ~/nf-repo || exit 1
echo "--- slope leg demo105 ---"
grep -n "slope probe" builds/demo105/cdp_test3.mjs
grep -n -B10 -A60 "slope probe crosses" builds/demo105/cdp_test3.mjs | head -120
echo "--- slope leg demo103 identical? ---"
diff <(grep -A60 "slope probe crosses" builds/demo103/cdp_test3.mjs) <(grep -A60 "slope probe crosses" builds/demo105/cdp_test3.mjs) && echo "SLOPE_LEG_IDENTICAL"
echo "--- game deltas: audio game3/world hunks touching movement/slope/carve ---"
git diff 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-audio-cues -- builds/demo104/game3.js > /tmp/audio-game3.diff 2>/dev/null; wc -l /tmp/audio-game3.diff; grep -n "^@@\|slope\|carve\|head-bob\|headBob\|footstep\|river\|tryChisel\|tryShapeStrike\|vy\|gravity\|standable" /tmp/audio-game3.diff | head -80
git diff 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-audio-cues -- builds/demo104/world.js > /tmp/audio-world.diff 2>/dev/null; wc -l /tmp/audio-world.diff; grep -n "^@@\|slope\|carve" /tmp/audio-world.diff | head -40
git diff 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-attack-anim -- builds/demo104/game3.js > /tmp/attack-game3.diff 2>/dev/null; wc -l /tmp/attack-game3.diff; grep -n "^@@\|slope\|carve\|ATTACK_ANIM" /tmp/attack-game3.diff | head -60
echo "--- full audio game3 diff ---"
cat /tmp/audio-game3.diff | head -250
echo "=== DIAG4 DONE ==="
