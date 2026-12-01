#!/bin/bash
set +e
D=~/nf-ship-ee1743/builds/demo170
W=$D/world.js; G=$D/game3.js; T=$D/test3.mjs
echo "=== generic hunt caller 2560,2660 ==="; sed -n '2560,2660p' "$W"
echo "=== strikeMonster recoil caller ==="; grep -n "_monsterStrikeRecoil\|strikeMonster" "$W" | head -20
echo "=== fox/player collision in game3 ==="; grep -n "solidAt\|isSolid\|collide\|playerPassable\|canStand\|blockAt.*player\|AABB\|radius" "$G" | head -80
echo "=== guardian mesh size game3 ==="; grep -n "guardian" "$G" | head -60
echo "=== swept/segment tests anywhere ==="; grep -n "swept\|segment.*passab\|lerp.*passab\|substep\|interpolat.*cell\|cellsAlong\|line.*cells" "$W" "$G" "$T" | head -40
echo "=== test counts summary ==="
for p in "_monsterPassable" "_monsterMove" "_monsterEnterable" "guardian" "DUNGEON" "inHall\|Hall wall\|hall.*wall"; do echo "$p test=$(grep -c "$p" "$T") world=$(grep -c "$p" "$W")"; done
grep -n "F-GAME-114\|fgame114\|f114" "$T" "$W" | head -40
