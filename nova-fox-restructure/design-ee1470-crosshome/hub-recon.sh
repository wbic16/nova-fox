#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===HEAD==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -20
echo "===DEMO92==="
ls -d builds/demo92 builds/demo93 2>&1
ls builds/demo92 | head -60
echo "--- counts/hashes ---"
for f in builds/demo92/cdp_test3.mjs builds/demo92/game3.js builds/demo92/world.js builds/demo92/test3.mjs builds/demo92/index.html builds/demo92/page3.html; do if [ -f "$f" ]; then echo "$f lines=$(wc -l < "$f") bytes=$(wc -c < "$f") sha256=$(sha256sum "$f" | cut -d' ' -f1)"; else echo "$f MISSING"; fi; done
grep -o "NF_SHIP_EE:[0-9]*" builds/demo92/index.html | head -5; echo "stamp_count=$(grep -o 'NF_SHIP_EE:' builds/demo92/index.html | wc -l)"
T=builds/demo92
echo "===CROSSHOME GREP cdp==="
grep -n "crossHomeToNova\|crossHomeSnap\|walkThroughRift" "$T/cdp_test3.mjs"
echo "===CROSSHOME DEF CONTEXT 120-280==="
sed -n '120,280p' "$T/cdp_test3.mjs" | cat -n | sed 's/^/REL /'
echo "--- raw numbered 140-260 ---"
awk 'NR>=140 && NR<=260 {printf "%d: %s\n", NR, $0}' "$T/cdp_test3.mjs"
echo "===KEY / EVAL HELPERS==="
awk 'NR>=1 && NR<=140 {printf "%d: %s\n", NR, $0}' "$T/cdp_test3.mjs"
echo "===CALL SITES CONTEXT==="
for ln in $(grep -n "await crossHomeToNova" "$T/cdp_test3.mjs" | cut -d: -f1); do echo ">>> call at $ln"; awk -v a=$((ln-45)) -v b=$((ln+35)) 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/cdp_test3.mjs"; done
echo "===TOUCH CROSSING FOR COMPARISON==="
grep -n "touch crossing\|touchSnap\|touchAttempt\|riftArmed" "$T/cdp_test3.mjs" | head -80
for ln in $(grep -n "touchSnap" "$T/cdp_test3.mjs" | head -1 | cut -d: -f1); do awk -v a=$((ln-40)) -v b=$((ln+90)) 'NR>=a && NR<=b {printf "%d: %s\n", NR, $0}' "$T/cdp_test3.mjs"; done
echo "===WALK / RIFT IN CDP==="
grep -n "walkThroughRift\|teleportTo\|keyDown\|pointer\|focus\| Rift\|rift" "$T/cdp_test3.mjs" | head -200
echo "===GAME RIFT / TRANSIT==="
grep -n "rift\|transit\|teleportTo\|walkThrough" "$T/game3.js" | head -300
echo "===WORLD RIFT==="
grep -n "rift\|transit" "$T/world.js" | head -120
