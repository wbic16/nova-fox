#!/bin/bash
set -u
G=~/nf-repo/builds/demo73/game3.js
echo "=== key helper ==="
sed -n '127,150p' /tmp/nf-e2e-54/harness.mjs
sed -n '235,260p' /tmp/nf-e2e-54/harness.mjs
echo "=== hurtPlayer def + callers ==="
grep -n "hurtPlayer\|state.hp -=\|state.hp--\|hp -= " $G | head -40
echo "=== hurtPlayer body ==="
awk '/function hurtPlayer/,/^}/' $G | head -60
echo "=== muted toggles ==="
grep -n "sfx.muted\|muted =" $G | head -20
echo "=== diff harness 53 vs 54 ==="
diff /tmp/nf-e2e-53/harness.mjs /tmp/nf-e2e-54/harness.mjs && echo IDENTICAL
echo "=== e2e.log 53 vs 54 fight24 segment ==="
grep -n -B4 -A2 "fight #24" /tmp/nf-e2e-53/e2e.log /tmp/nf-e2e-54/e2e.log
echo "=== timing: e2e durations ==="
ls -l --time-style=full-iso /tmp/nf-e2e-53/e2e.log /tmp/nf-e2e-54/e2e.log
grep -c "ok " /tmp/nf-e2e-53/e2e.log /tmp/nf-e2e-54/e2e.log
