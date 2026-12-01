#!/bin/bash
set +e
cd ~/nf-repo || exit 1
F=builds/demo81/cdp_test3.mjs
T=builds/demo81/test3.mjs
echo "=== A test3 refs to cdp ==="
grep -c "cdp_test3" "$T"; echo "count_exit=$?"
grep -n "cdp" "$T" | head -20
echo "=== B test3 refs to crossHome/touchSnap/e2e harness ==="
grep -n "crossHomeToNova" "$T" | head; grep -n "touchSnap" "$T" | head
echo "=== C consoleErrors collection L260-300 ==="
awk 'NR>=258 && NR<=300 {printf "%d: %s\n", NR, $0}' "$F"
echo "=== D evalJs full L111-126 ==="
awk 'NR>=111 && NR<=126 {printf "%d: %s\n", NR, $0}' "$F"
echo "=== E touch fix comment block L1392-1432 ==="
awk 'NR>=1392 && NR<=1432 {printf "%d: %s\n", NR, $0}' "$F"
echo "=== F touch loop L1433-1467 ==="
awk 'NR>=1433 && NR<=1467 {printf "%d: %s\n", NR, $0}' "$F"
echo "=== G surfaceY / heightAt in harness ==="
grep -n "surfaceY\|heightAt" "$F" | head -20
echo "=== H pitch/onGround/vel in state via harness ==="
grep -n "state\.pitch\|state\.onGround\|state\.vel" "$F" | head -20
echo "=== I rift object usage L825-845 (rift pos fields) ==="
awk 'NR>=825 && NR<=845 {printf "%d: %s\n", NR, $0}' "$F"
echo "=== J section headers near callsites ==="
grep -n "console.*carve\|CONSOLE\|the in-game test console" "$F" | head -10
awk 'NR>=1755 && NR<=1770 {printf "%d: %s\n", NR, $0}' "$F"
echo "=== K final summary lines L2480-2496 ==="
awk 'NR>=2480 && NR<=2496 {printf "%d: %s\n", NR, $0}' "$F"
echo "=== L game3 state fields (rift shape, pitch def) ==="
grep -n "pitch:" builds/demo81/game3.js | head -5
grep -n "rift = \|rift:" builds/demo81/game3.js | head -10
grep -n "state = {" builds/demo81/game3.js | head -5
echo "=== DONE2 ==="
