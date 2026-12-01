#!/bin/bash
set +e
echo "=== CONFLICT INSPECTION EE1618 ==="
for F in /tmp/c1618-merged-F93-test3.mjs /tmp/c1618-merged-F94-world.js /tmp/c1618-merged-F94-test3.mjs /tmp/c1618-merged-F96-world.js /tmp/c1618-merged-F96-test3.mjs /tmp/c1618-merged-F97-game3.js; do
  echo "##### $F bytes=$(wc -c < $F) #####"
  grep -n '^<<<<<<<\|^=======$\|^>>>>>>>' $F | head -20
  S=$(grep -n '^<<<<<<<' $F | head -1 | cut -d: -f1)
  echo "--- first conflict region (start=$S) ---"
  sed -n "$((S>6?S-6:1)),$((S+30))p" $F
done
echo "=== INSPECT DONE ==="
