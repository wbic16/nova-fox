#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo99
echo "===game3 PORTAL_ORDER==="
grep -n "PORTAL_ORDER" "$T/game3.js" | head
sed -n '10300,10320p' "$T/game3.js"
echo "===buildMonsterMesh==="
grep -n "buildMonsterMesh\|MONSTER_INTROS\|introKindKey" "$T/game3.js" | head -30
sed -n '4650,4700p' "$T/game3.js"
echo "---mesh branches---"
grep -n "kind ===\|kind==\|=== \"" "$T/game3.js" | sed -n '1,120p'
echo "===hurt/morph==="
sed -n '330,400p' "$T/game3.js"
echo "===INTROS==="
sed -n '4860,4950p' "$T/game3.js"
echo "===rift carry==="
grep -n "pale\|reach" "$T/game3.js" | head -80
echo "===test3 per-kind==="
grep -n "pale\|reachRises\|PALE\|REACH" "$T/test3.mjs" | head -100
grep -n "Rises" "$T/test3.mjs" | head -40
sed -n '20,30p' "$T/test3.mjs"
