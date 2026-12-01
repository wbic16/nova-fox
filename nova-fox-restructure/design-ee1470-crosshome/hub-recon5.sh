#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo92
echo "=== cdp Backquote / nfconsole close ==="
grep -n "Backquote\|nfConsole\|nfconsole" "$T/cdp_test3.mjs"
echo "=== game nfconsole key handling 12030-12130 ==="
awk 'NR>=12030 && NR<=12130 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
echo "=== game MENU_PANELS list ==="
grep -n "MENU_PANELS" "$T/game3.js" | head
for ln in $(grep -n "MENU_PANELS =" "$T/game3.js" | cut -d: -f1 | head -1); do awk -v a=$((ln-2)) -v b=$((ln+6)) 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/game3.js"; done
echo "=== teleportTo body 13140-13190 ==="
awk 'NR>=13140 && NR<=13200 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
echo "=== riftStep full 7486-7532 ==="
awk 'NR>=7486 && NR<=7532 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
echo "=== showRiftEnd rift object 7137-7155 ==="
awk 'NR>=7137 && NR<=7155 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
echo "=== main loop update gating 11700-11740 ==="
awk 'NR>=11700 && NR<=11745 {printf "%d: %s\n", NR, $0}' "$T/game3.js"
echo "=== Jenkins 88/89 crossHome lines from harvest (local evidence ref) ==="
echo "see harvest-ee1469/jenkins.out"
