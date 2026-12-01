#!/bin/bash
set -e
D=~/nf-ship66/builds/demo66
grep -n "LIFE_N =" $D/world.js | head -3
grep -n "log(op" $D/world.js | head -3; sed -n '/^  log(/,/^  }/p' $D/world.js | head -20
grep -n "DUNGEON = \|realm:" $D/world.js | head -5
if [ -e ~/nf-item6 ]; then echo "ITEM6_EXISTS"; else
  git -C ~/nf-repo worktree add -b item6-cinder-husk ~/nf-item6 55e32f7a01b6a4d8e0e423688c4359ef131ff0c3 2>&1
fi
ls ~/nf-item6/builds/demo66/index.html && cp -a ~/nf-item6/builds/demo66 ~/nf-item6/builds/demo67 && echo COPIED
ls ~/nf-item6/audio/narration-audio-joy/ | head -3; ls ~/nf-item6/media/ 2>&1 | head -3
cd ~/nf-item6/builds/demo67 && timeout 600 node test3.mjs > /tmp/demo67-baseline.log 2>&1; echo "BASELINE_EXIT=$?"; tail -3 /tmp/demo67-baseline.log
