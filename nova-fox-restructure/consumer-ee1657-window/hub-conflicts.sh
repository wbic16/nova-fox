#!/bin/bash
set +e
cd /tmp/c1657 || exit 1
for f in ATMO_LIGHT-conflict-test3.mjs ATMO_WATER-conflict-world.js ATMO_WATER-conflict-test3.mjs ATMO_WIND-conflict-world.js ATMO_WIND-conflict-game3.js ATMO_WIND-conflict-test3.mjs HISTORIC-conflict-test3.mjs; do
  echo "===== $f ====="
  grep -n -B4 -A40 '^<<<<<<<' "$f" | head -120
done
echo "=== DONE ==="
