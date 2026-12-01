#!/bin/bash
set +e
echo "--- monsterMaxHp in other/current/base ---"
for f in other-world.js current-world.js base-world.js; do echo "== $f"; grep -n -A 6 "function monsterMaxHp" /tmp/ee1624/$f; done
echo "--- moss kind references in other world ---"
grep -n '"moss"' /tmp/ee1624/other-world.js | head
grep -n '"moss"' /tmp/ee1624/current-world.js | head -20
echo "--- F94 pins mentioning moss? ---"
grep -n "moss" /tmp/ee1624/other-test3.mjs | grep -i "94\|maxHp" | head
echo "--- game3/page merged check ---"
grep -n "bossbar\|syncHpBarSprite\|hpBarSprites" /tmp/ee1624/merged-game3.js | head -20
grep -n "bossbar\|boss-fill" /tmp/ee1624/merged-page3.html | head
grep -c "F-GAME-93\|aggroDiag" /tmp/ee1624/merged-game3.js
echo "=== INSPECT3 DONE ==="
