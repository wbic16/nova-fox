#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== teleportTo demo90 ==="; grep -n "teleportTo" builds/demo90/game3.js | head; s=$(grep -n "teleportTo:" builds/demo90/game3.js | head -1 | cut -d: -f1); if [ -n "$s" ]; then a=$((s-2)); b=$((s+12)); sed -n "${a},${b}p" builds/demo90/game3.js; fi
grep -n "teleportTo" builds/demo90/cdp_test3.mjs | head
echo "=== monsterWorldPos demo90 ==="; s=$(grep -n "function monsterWorldPos" builds/demo90/game3.js | cut -d: -f1); echo line=$s; e=$((s+25)); sed -n "${s},${e}p" builds/demo90/game3.js
echo "=== monsterWorldPos demo88 ==="; s=$(grep -n "function monsterWorldPos" builds/demo88/game3.js | cut -d: -f1); echo line=$s; e=$((s+25)); sed -n "${s},${e}p" builds/demo88/game3.js
echo "=== all hurtPlayer callers demo90 ==="; grep -n "hurtPlayer(" builds/demo90/game3.js
echo "=== yaw state init + harness yaw before fight section ==="; grep -n "yaw" builds/demo90/game3.js | grep -i "state.yaw =\|yaw:" | head; grep -n "state.yaw\|teleportTo" builds/demo90/cdp_test3.mjs | head -40
echo "=== world fightTick surface actions ==="; grep -n "spit\|lunge\|_fightTick\|fightEvents\|drainFightEvents" builds/demo90/world.js | head -60
echo "=== world diff 88->90 fight/monster relevant ==="; diff -u builds/demo88/world.js builds/demo90/world.js > /tmp/diff8890-world.txt; wc -l /tmp/diff8890-world.txt; grep -n "^@@" /tmp/diff8890-world.txt; grep -n "spit\|lunge\|fight\|monster" /tmp/diff8890-world.txt | head -60
echo "=== game diff hunk at monsterWorldPos / 5994 ==="; sed -n '268,290p' /tmp/diff8890-game3.txt
echo "=== muted / audioState ==="; grep -n "muted" builds/demo90/game3.js | head -20; grep -n "audioState" builds/demo90/game3.js builds/demo90/cdp_test3.mjs | head
echo "=== surface monster fight action def ==="; grep -n "\"surface\"\|kind === \"surface\"\|surface:" builds/demo90/world.js | head -30
grep -n "monsterActionDamage" builds/demo90/game3.js | head; s=$(grep -n "function monsterActionDamage" builds/demo90/game3.js | cut -d: -f1); if [ -n "$s" ]; then e=$((s+15)); sed -n "${s},${e}p" builds/demo90/game3.js; fi
echo "=== DONE ==="
