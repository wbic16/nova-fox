#!/bin/bash
set +e
echo "=== DIAG4 DAMAGE SCALE + CONTEXT ==="
cd ~/nf-repo || exit 1
G=builds/demo109/game3.js
W=builds/demo109/world.js
echo "--- monsterActionDamage def ---"
grep -n "function monsterActionDamage\|monsterActionDamage =" "$G" "$W"
for f in "$G" "$W"; do L=$(grep -n "function monsterActionDamage" "$f" | head -1 | cut -d: -f1); if [ -n "$L" ]; then echo "== $f:$L =="; sed -n "${L},$((L+15))p" "$f"; fi; done
echo "--- ev.damage origins (monster action events) ---"
grep -n "damage:" "$G" "$W" | head -30
echo "--- line 12768 context (hp=maxHp) ---"
sed -n '12755,12780p' "$G"
echo "--- teleportTo def: does it heal/reset hp? ---"
grep -n "teleportTo" "$G" | head
TL=$(grep -n "teleportTo:" "$G" | head -1 | cut -d: -f1); echo "teleport_line=$TL"; sed -n "$((TL-2)),$((TL+20))p" "$G"
echo "--- earlier suite legs that damage the fox (cdp 1020-1160 excerpt markers) ---"
sed -n '1025,1045p' builds/demo109/cdp_test3.mjs
echo "--- monster spawns in world.js nova ---"
grep -n "spawnMonster" "$W" | head -40
echo "--- monster wander/roam: do monsters move toward fox? ---"
grep -n "aggro\|chase\|moveToward\|roam\|wander" "$W" | head -30
echo "--- #116 console: earlier damage/death evidence lines ---"
grep -n "hp\|dead\|hurt\|went down\|BEAT-death" /tmp/e2e116-console.txt | head -40
echo "--- #116 full FAIL/ok count + check total ---"
grep -c "  ok" /tmp/e2e116-console.txt; grep -n "E2E-SUMMARY" /tmp/e2e116-console.txt
echo "--- cross-run slope history from saved consoles if present ---"
ls -l /tmp/c1*.txt /tmp/e2e11*.txt 2>/dev/null
for f in /tmp/c107.txt /tmp/c112.txt /tmp/c113.txt /tmp/c114.txt /tmp/c115.txt; do if [ -f "$f" ]; then echo "== $f =="; grep -E "slope probe crosses|E2E-SUMMARY" "$f"; grep -o "foxSnapBefore[^|]*" "$f" | head -2; grep -o "foxSnap pos=[^|]*" "$f" | head -2; fi; done
echo "=== DIAG4 DONE ==="
