#!/bin/bash
set -u
WT=~/nf-ship-ee1768; G=$WT/builds/demo174/game3.js; W=$WT/builds/demo174/world.js; T=$WT/builds/demo174/test3.mjs
echo "=== world ear helpers ==="; sed -n '4828,4842p' $W | nl -ba -v4828
echo "=== monster event handler 7620,7700 ==="; sed -n '7620,7700p' $G | nl -ba -v7620
echo "=== strikeMonster fox strike 8070,8230 ==="; sed -n '8070,8230p' $G | nl -ba -v8070
echo "=== second strike path 8285,8360 ==="; sed -n '8285,8360p' $G | nl -ba -v8285
echo "=== precedents _last / At maps / performance.now assignment ==="
grep -n "_lastSound\|lastSound\|lastHeard\|_princeSnapFired\|captainRoarAt\|monsterHitAt\|whistlerWhistleAt\|honeybearHumAt\|longearsTickAt\|princeSnapAt\|banterLast" $G | head -n 120
grep -n "_last\|LastAt\|last.*At" $W | head -n 80
echo "=== sfx return / ctx gating pattern counts ==="
grep -n "if (!this.ctx || this.muted) return" $G | head -n 60
grep -n "return.*sfx\.\|sfx\..*return\|if (sfx" $G | head
echo "=== syncPrince caller ==="; grep -n "syncPrince\|syncLongEars\|syncCaptain\|syncHoneybear" $G
echo "=== demo175 free check ==="
ls -d ~/nf-ship-ee1768/builds/demo175 ~/nf-repo/builds/demo175 2>&1; git -C ~/nf-repo ls-tree --name-only 07369836a7a2ccac2c01de9a1aa102662d1c3018 builds/ 2>&1 | grep demo175 || echo "no demo175 in stamp tree"
ls ~/nf-*/builds/demo175 2>&1 | head
echo "=== test prince block 8900,8970 ==="; sed -n '8900,8970p' $T | nl -ba -v8900
echo "=== test writer-pin precedents: gameSrc includes with assignment ==="
grep -n "gameSrc.*includes.*= \|includes(\".*_.*=.*\")\|_lastSoundAt\|princeSoundSeen\|monsterHurt.*gameSrc\|gameSrcP.includes" $T | head -n 120
