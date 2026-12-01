#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== game3.js nfLegSlope + helpers L11700-11860 ==="
awk 'NR>=11700 && NR<=11860 {printf "%d: %s\n", NR, $0}' builds/demo82/game3.js
echo "=== sha256 demo81 vs demo82 ==="
for f in world.js game3.js economy.js forms.js ideas.js page3.html test3.mjs index.html cdp_test3.mjs; do
  a=$(sha256sum builds/demo81/$f 2>/dev/null | cut -d' ' -f1)
  b=$(sha256sum builds/demo82/$f 2>/dev/null | cut -d' ' -f1)
  if [ "$a" = "$b" ]; then echo "IDENTICAL $f $a"; else echo "DIFFER $f demo81=$a demo82=$b"; fi
done
echo "=== diff -rq demo81 demo82 ==="
diff -rq builds/demo81 builds/demo82 | head -40
echo "=== demo85 existence now ==="
ls -d builds/demo85 2>&1; ls -d builds/demo83 builds/demo84 2>&1
echo "=== diff game3.js demo81 vs demo82 (slope region check) ==="
diff builds/demo81/game3.js builds/demo82/game3.js | head -20; echo "game3_diff_exit=$?"
diff builds/demo81/world.js builds/demo82/world.js | head -20; echo "world_diff_exit=$?"
echo "=== git show c8e7068 stat ==="
git show --stat --oneline c8e7068 | head -20
echo "DIAG5_DONE"
