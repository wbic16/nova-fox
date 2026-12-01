#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
for d in demo5 demo20 demo13 demo16 demo17 demo19 demo22 demo23; do
  echo "--- $d build3.py reads ---"
  grep -n 'read("\|read('"'"' \|inline\|_js =' $d/build3.py | grep -v '^\s*#' | head -20
done
echo '=== demo13 world.js delta vs demo5 (summary) ==='
diff builds/demo5/world.js builds/demo13/world.js 2>/dev/null | head -5
diff demo5/world.js demo13/world.js | grep -c '^[<>]'
diff demo5/world.js demo13/world.js | grep '^[<>]' | head -20
echo '=== demo17 NARRATION.md delta vs demo5 ==='
diff demo5/NARRATION.md demo17/NARRATION.md | head -30
