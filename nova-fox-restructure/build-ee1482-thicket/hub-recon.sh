#!/bin/bash
set +e
cd ~/nf-repo/builds/demo93 || exit 9
echo "=== fight tables ==="; grep -n "FIGHT_STAGE_TICKS\|FIGHT_STAGE_NAMES\|MONSTER_ACTIONS\|FIGHT_ACTION_BASE_TICKS\|MONSTER_ACCEL" world.js | head -20
sed -n '385,400p;505,545p' world.js
echo "=== rises ==="; grep -n "Rises\|riseKind" world.js | head -40
sed -n '1335,1360p;3365,3430p' world.js
echo "=== spawn hp/role ==="; sed -n '2340,2400p' world.js
echo "=== pack/share/noteSeen ==="; grep -n "_noteSeen\|PACK_SHARE\|strike-share\|surface.*flicker.*undercut" world.js | head -60
echo "=== realmSurfaceCount ==="; sed -n '2190,2230p' world.js
echo "=== strikeMonster ==="; sed -n '2445,2500p' world.js
echo "=== hunt lists ==="; grep -n 'kind === "surface"' world.js | head -40
