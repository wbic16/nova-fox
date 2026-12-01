#!/bin/bash
set +e
cd ~/nf-repo || exit 1
D=builds/demo94
echo "=== game3.js nfWalkProbe / rift-slope around 12180-12340 ==="
sed -n '12180,12340p' $D/game3.js
echo "=== dead flag: what sets state.dead / hp<=0 ==="
grep -n "dead = true\|\.dead =\|hp <= 0\|hp<=0\|die()\|onDeath\|respawn" $D/game3.js | head -40
echo "=== diff demo93->demo94 game3.js hunk headers ==="
diff -u builds/demo93/game3.js $D/game3.js | grep -E "^@@" | head -40
echo "=== diff demo93->demo94 world.js hunk headers ==="
diff -u builds/demo93/world.js $D/world.js | grep -E "^@@" | head -40
echo "=== diff demo93->demo94 cdp_test3.mjs ==="
diff -q builds/demo93/cdp_test3.mjs $D/cdp_test3.mjs; echo "(no output above = identical harness)"
echo "=== thicket hunks touch slope/terrain/heightAt/surfaceY? ==="
diff -u builds/demo93/world.js $D/world.js | grep -iE "^\+.*(surfaceY|heightAt|terrain|rise|carve)" | head -20
diff -u builds/demo93/game3.js $D/game3.js | grep -iE "^\+.*(surfaceY|heightAt|nfWalkProbe|rift-slope|probe)" | head -20
echo "=== 93 vs 94 console diff (full) ==="
diff /tmp/diag1486-93.txt /tmp/diag1486-94.txt
echo "=== crossHome failed attempts per build (exit crossed=false lines) ==="
for BN in 92 93 94; do echo "build $BN:"; grep -c "exit crossed=false" /tmp/diag1486-$BN.txt; grep "exit crossed=" /tmp/diag1486-$BN.txt; done
