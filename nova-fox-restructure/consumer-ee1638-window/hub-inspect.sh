#!/bin/bash
set +e
echo "=== F98 CONFLICT REGION (conflict-f98-test3.mjs) ==="
grep -n '^<<<<<<<\|^|||||||\|^=======\|^>>>>>>>' /tmp/c1638/conflict-f98-test3.mjs
S=$(grep -n '^<<<<<<<' /tmp/c1638/conflict-f98-test3.mjs | head -1 | cut -d: -f1)
E=$(grep -n '^>>>>>>>' /tmp/c1638/conflict-f98-test3.mjs | head -1 | cut -d: -f1)
echo "hunk_lines=$S..$E"
sed -n "$((S>25?S-25:1)),$((S+12))p" /tmp/c1638/conflict-f98-test3.mjs
echo "--- [hunk middle elided in this excerpt; full file hub-side /tmp/c1638/conflict-f98-test3.mjs] ---"
sed -n "$((E-12)),$((E+15))p" /tmp/c1638/conflict-f98-test3.mjs
echo "hunk_total_lines=$((E-S+1))"
echo "ours_side_lines=$(( $(sed -n "${S},${E}p" /tmp/c1638/conflict-f98-test3.mjs | grep -n '^|||||||' | head -1 | cut -d: -f1) - 2 ))"
echo "=== INSPECT DONE ==="
