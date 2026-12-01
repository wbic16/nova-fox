#!/bin/bash
# Read-only recon pass 3: port/dial path, crossHomeToNova, guardian death, world.js exports
cd ~/nf-repo/builds/demo82 || exit 1
echo "=== A. crossHomeToNova (all files) ==="
grep -rn "crossHomeToNova" game3.js world.js cdp_test3.mjs | head -30
echo "=== B. S.O.S. / sos path (game3.js) ==="
grep -n "SOS\|sosHome\|crossHome" game3.js | head -40
echo "=== C. dial open / refusal (game3.js) ==="
grep -n "openDial\|dialOpen\|showDial\|toggleDial" game3.js | head -20
echo "=== D. dial + dungeon/combat gates ==="
grep -n "inDungeon" game3.js | sed -n '1,40p'
echo "=== E. guardian death in strikeMonster (world.js 2160,2240) ==="
sed -n '2160,2240p' world.js
echo "=== F. world.js exports ==="
grep -n "^export" world.js | head -70
