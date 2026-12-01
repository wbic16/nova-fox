#!/bin/bash
set +e
echo "=== TX/TY DECLARATIONS ==="
for v in base tuned flick merged; do
  f=/tmp/nf1373/$v/world.js
  [ "$v" = "merged" ] && f=/tmp/nf1373/merged/world.js
  echo "--- $v ---"
  grep -n -E "(let|const|var) (tx|ty|pcx|pcy)\b" $f | head -10
  grep -n "tx = \|ty = " $f | head -10
done
echo "--- tuned context around pursuit tx decl ---"
grep -n "const tx" /tmp/nf1373/tuned/world.js | head -3
N=$(grep -n "const tx" /tmp/nf1373/tuned/world.js | head -1 | cut -d: -f1)
sed -n "$((N-25)),$((N+12))p" /tmp/nf1373/tuned/world.js
echo "--- base context same area (let?) ---"
grep -n "let tx" /tmp/nf1373/base/world.js | head -3
