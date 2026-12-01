#!/bin/bash
set -u
D=~/nf-build-ee1710/builds/demo163
grep -c "FIGHT_STAGE_TICKS" "$D/test3.mjs"; grep -n "FIGHT_STAGE_TICKS" "$D/test3.mjs" | head -3
grep -c "FIGHT_ACTION_BASE_TICKS" "$D/test3.mjs" || true
grep -n "angleWrap" "$D/game3.js" | head -2
grep -n "monsterWorldPos" "$D/game3.js" | head -2
