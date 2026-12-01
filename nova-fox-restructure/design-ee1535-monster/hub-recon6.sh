#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo99
echo "===eye ternary + mesh head==="
sed -n '4660,4760p' "$T/game3.js"
echo "===hurt morph pale/reach==="
grep -n "175\|148\|610\|950" "$T/game3.js" | head -40
sed -n '340,390p' "$T/game3.js"
echo "===MONSTER_INTROS==="
grep -n "MONSTER_INTROS" "$T/game3.js"
sed -n '4920,5010p' "$T/game3.js"
echo "===rift lists==="
grep -n "reach.*pale\|pale.*reach" "$T/game3.js" | head -20
sed -n '7330,7345p' "$T/game3.js"; sed -n '7600,7620p' "$T/game3.js"
echo "===PORTAL_ORDER full==="
grep -n -A3 "PORTAL_ORDER =" "$T/game3.js"
echo "===test pale section header==="
grep -n "THE PALE\|PALE:" "$T/test3.mjs" | head -20
