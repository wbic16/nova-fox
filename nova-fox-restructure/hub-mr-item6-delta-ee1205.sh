#!/bin/bash
set -u
cd /home/wbic16/nf-item6/builds || exit 1
echo "=== diff -rq demo66 demo67 ==="
diff -rq demo66 demo67 || true
echo "=== per-file stat vs demo66 ==="
for f in world.js game3.js test3.mjs index.html _built_module3.mjs; do
  echo "--- $f ---"
  diff --stat demo66/$f demo67/$f 2>/dev/null || diff demo66/$f demo67/$f | head -1
  sha256sum demo66/$f demo67/$f
done
echo "=== numstat world/game/test ==="
for f in world.js game3.js test3.mjs; do printf "%s " "$f"; diff demo66/$f demo67/$f | grep -c '^[<>]' || true; done
ls demo66 >/dev/null && echo demo66_present=yes
