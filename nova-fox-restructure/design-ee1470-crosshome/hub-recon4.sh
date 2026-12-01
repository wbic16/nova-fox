#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo92
echo "=== state.rift definition ==="
grep -n "state\.rift\b\|riftLink\|get rift\|showRiftEnd\|closeRift\|function riftStep\|endTransit\|beginTransit" "$T/game3.js" | head -120
for ln in $(grep -n "function showRiftEnd\|function closeRift\|function riftStep\|function endTransit" "$T/game3.js" | cut -d: -f1); do echo ">>> at $ln"; awk -v a=$((ln-3)) -v b=$((ln+70)) 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/game3.js"; done
echo "=== teleportTo def ==="
grep -n "teleportTo:" "$T/game3.js" | head
grep -n "teleportTo" "$T/game3.js" | head -20
echo "=== menuIsOpen / panels ==="
grep -n "function menuIsOpen\|function toggleBoard\|function toggleRealms\|board.*display\|state\.scheme" "$T/game3.js" | head -80
for ln in $(grep -n "function menuIsOpen" "$T/game3.js" | cut -d: -f1 | head -1); do awk -v a=$ln -v b=$((ln+25)) 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/game3.js"; done
echo "=== second keydown 11471 and console keydown 12081, 12662 ==="
awk 'NR>=11471 && NR<=11560 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
awk 'NR>=12060 && NR<=12120 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
awk 'NR>=12655 && NR<=12690 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
echo "=== cdp between 1730 and 1888: check names ==="
awk 'NR>=1730 && NR<=1890 && (/check\(/ || /await key/ || /toggle|click\(\)|menu|board|realms|console|conRun/) {printf "%d: %s\n", NR, $0}' "$T/cdp_test3.mjs"
echo "=== cdp fox vision tail 1760-1842 ==="
awk 'NR>=1760 && NR<=1842 {printf "%d: %s\n", NR, $0}' "$T/cdp_test3.mjs"
echo "=== scheme changes in cdp ==="
grep -n "scheme\|AWEF\|WASD" "$T/cdp_test3.mjs" | head -60
echo "=== keys Set def in game ==="
grep -n "const keys\|let keys\|keys = new" "$T/game3.js"
echo "=== riftEnd ==="
for ln in $(grep -n "function riftEnd" "$T/game3.js" | cut -d: -f1 | head -1); do awk -v a=$ln -v b=$((ln+55)) 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/game3.js"; done
