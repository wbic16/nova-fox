#!/bin/bash
set +e
W=/tmp/w159.js
echo "=== phase assignment ==="
grep -n "\.phase = \|phase = \|phase:" $W | head -20
echo "=== engaged assignment ==="
grep -n "engaged = \|engaged=true\|\.engaged" $W | head -25
echo "=== monster tick 2390-2560 ==="
sed -n '2390,2560p' $W
echo "=== DIAG11 DONE ==="
