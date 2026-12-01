#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo92
show(){ echo ">>> $1 lines $2-$3"; awk -v a=$2 -v b=$3 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/game3.js"; }
show STATE 85 135
show OPENRIFT 6840 6920
show OPENRIFT_BODY 7155 7330
show CHORDTARGET 7500 7580
show CROSSING 7680 7820
show UPDATEPLAYER 5464 5750
show KEYDOWN 11185 11345
show KEYSCHEME 2030 2140
show TELEPORT grep_placeholder 1 1
grep -n "teleportTo" "$T/game3.js" | head -20
for ln in $(grep -n "teleportTo" "$T/game3.js" | cut -d: -f1 | head -3); do awk -v a=$((ln-5)) -v b=$((ln+45)) 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/game3.js"; echo "---"; done
echo "=== keys object ==="
grep -n "const keys\|let keys\|keys =\|keys\[" "$T/game3.js" | head -80
grep -n "state\.keys\|inputState\|heldKeys" "$T/game3.js" | head -40
show NFCON_RIFT 12180 12360
echo "=== between site1 and site2 in cdp: sections summary ==="
grep -n "^  // \|^  check\|section" "$T/cdp_test3.mjs" | sed -n '1,400p' | awk -F: '$1>1730 && $1<1890'
echo "=== cdp lines 1760-1845 ==="
awk 'NR>=1760 && NR<=1845 {printf "%d: %s\n", NR, $0}' "$T/cdp_test3.mjs"
