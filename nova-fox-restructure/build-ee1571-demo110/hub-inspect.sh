#!/bin/bash
set +e
echo "=== INSPECT EE1571 demo109 slope leg START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
grep -n "terrain.steep\|foxSnapBefore\|rift-slope\|slope probe crosses" builds/demo109/cdp_test3.mjs | head -40
echo "--- absolute lines 2100-2160 ---"
awk 'NR>=2100 && NR<=2160 {printf "%d: %s\n", NR, $0}' builds/demo109/cdp_test3.mjs
echo "--- existing evaluate idiom examples (hp / heal / restore) ---"
grep -n "state.hp\|maxHp\|speedrunArm\|full.*restore\|heal" builds/demo109/cdp_test3.mjs | head -60
echo "--- evalJs definition ---"
grep -n "evalJs" builds/demo109/cdp_test3.mjs | head -20
echo "=== INSPECT DONE ==="
