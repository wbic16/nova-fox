#!/bin/bash
set +e
echo "=== INSPECT TAILS ==="
for f in current-test3.mjs other-test3.mjs base-test3.mjs; do
  echo "--- $f lines=$(wc -l < /tmp/ee1622/$f) ---"
  tail -8 /tmp/ee1622/$f | cat -A | tail -8
done
echo "--- resolved (builds/demo136/test3.mjs) lines=$(wc -l < ~/nf-producer-ee1622-f93/builds/demo136/test3.mjs) ---"
tail -8 ~/nf-producer-ee1622-f93/builds/demo136/test3.mjs | cat -A
echo "--- other: F93 block start line ---"
grep -n "F-GAME-93 (EE 1610)" /tmp/ee1622/other-test3.mjs
grep -n "PRESENCE FIX" /tmp/ee1622/current-test3.mjs
echo "--- base tail context: what follows melt-cue block in base ---"
grep -n "XS-2 pin (F-GAME-86 cue)" /tmp/ee1622/base-test3.mjs
wc -l /tmp/ee1622/base-test3.mjs
sed -n '13200,13215p' /tmp/ee1622/base-test3.mjs
echo "=== INSPECT DONE ==="
