#!/bin/bash
set +e
cd ~/nf-repo || exit 1
STAMP=07369836a7a2ccac2c01de9a1aa102662d1c3018
echo "=== syncPrince full ==="
git show $STAMP:builds/demo174/game3.js | sed -n '6460,6560p'
echo "=== audio object around 470,560 ==="
git show $STAMP:builds/demo174/game3.js | sed -n '470,560p'
echo "=== test prince ear pin ==="
git show $STAMP:builds/demo174/test3.mjs | sed -n '8928,8960p'
echo "=== grep all assignments to _lastSoundAt (writes) across whole repo at stamp ==="
git grep -n "_lastSoundAt" $STAMP -- builds/demo174/ 2>/dev/null
echo "=== sound-producing functions in game3.js ==="
git show $STAMP:builds/demo174/game3.js | grep -n "noise(\|playTone\|playWhistle\|branchSnap\|snap()\|class.*Audio\|const audio\|let audio\|AudioEngine\|sfx\|Sfx\|play(" | head -n 120
echo "=== music.js identifiers ==="
git show $STAMP:builds/demo174/music.js | head -n 80
echo "=== grep _lastSoundAt in any other demo / branch? only stamp counted above ==="
echo "=== other named open engine remainders: grep log tail locally is parent job; hub F-GAME list ==="
git show $STAMP:builds/demo174/game3.js | grep -n "TODO\|FIXME\|dormant\|not yet wired\|no shipped system" | head -n 60
