#!/bin/bash
set +e
cd ~/nf-repo/builds/demo85 || exit 1
echo "=== DIAG4 ==="
echo "--- nfLegSlope full (game3 11848-11880) ---"
sed -n '11848,11880p' game3.js
echo "--- riftStep (game3 7284,7335) ---"
sed -n '7284,7335p' game3.js
echo "--- beginTransit (7093,7130) ---"
sed -n '7093,7130p' game3.js
echo "--- NF_TRIGGER2 comment (11575,11590) ---"
sed -n '11575,11590p' game3.js
echo "--- harness: where is fox before console probes? search delta/realm in cdp_test3.mjs ---"
grep -n -i "delta" cdp_test3.mjs | head -40
echo "--- harness console section start + preceding realm setup (1760,1800) ---"
sed -n '1760,1800p' cdp_test3.mjs
echo "--- harness around slope (2000,2055) ---"
sed -n '2000,2055p' cdp_test3.mjs
echo "--- harness: any travel to delta before line 2028? grep goto/teleport/realm ---"
grep -n "state.realm\|realm.*nova\|goRealm\|travelTo\|setRealm" cdp_test3.mjs | head -60
echo "--- world.js _fightTick def + is it in diff? ---"
grep -n "_fightTick\|monsterActionInterval\|spit" world.js | head -40
echo "--- world.js functions containing diff hunks: grep function defs near hunk lines ---"
grep -n "^  [a-zA-Z_]*(\|^export function\|^function" world.js | awk -F: '$1<1250' | tail -20
echo "--- deltaRiver + heightAt excerpt (835,870 / 936,940) ---"
sed -n '835,870p' world.js; sed -n '936,940p' world.js
echo "--- computeCarried / blunder cross context game3 7026,7040 and 7300,7335 already above; monsterWorldPos ---"
grep -n "monsterWorldPos" game3.js | head
echo "--- _createScroll excerpt world 1195,1215 ---"
sed -n '1195,1215p' world.js
echo "--- spawnMonster excerpt 2070,2095 ---"
sed -n '2070,2095p' world.js
echo "--- strikeMonster def line ---"
grep -n "strikeMonster" world.js | head
echo "DIAG4_DONE"
