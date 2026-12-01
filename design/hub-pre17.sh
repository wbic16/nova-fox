#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
echo '=== banter audio hook: key lookups in demo17 ==='
grep -n "banter-\|NARRATION_AUDIO\|narration.play\|playBeat" demo17/banter.js demo17/game3.js | head -15
echo '=== NARRATION.md: demo17 vs demo24(current) ==='
sha256sum demo17/NARRATION.md demo24/NARRATION.md demo20/NARRATION.md
diff demo17/NARRATION.md demo24/NARRATION.md | head -10
echo '=== demo17 build3 audio section vs demo5 ==='
diff demo5/build3.py demo17/build3.py | head -20
