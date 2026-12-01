#!/bin/bash
set +e
echo "=== DIAG test3.mjs XS1 conflict ==="
ls -la /tmp/c1591-merged /tmp/c1591-union 2>&1
echo "merged_lines=$(wc -l < /tmp/c1591-merged) union_lines=$(wc -l < /tmp/c1591-union)"
echo "--- conflict markers in /tmp/c1591-merged ---"
grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/c1591-merged
M=$(grep -n '^<<<<<<<' /tmp/c1591-merged | head -1 | cut -d: -f1)
echo "first_marker_line=$M"
if [ -n "$M" ]; then S=$((M-25)); [ $S -lt 1 ] && S=1; E=$((M+120)); sed -n "${S},${E}p" /tmp/c1591-merged | cat -n | head -160; fi
echo "--- tails ---"
echo "BASE tail:"; tail -5 /tmp/c1591-xs1base-test3.mjs
echo "PROD tail:"; tail -5 /tmp/c1591-xs1prod/test3.mjs
echo "CUR (post-D1 demo120 pre-XS1 was overwritten; reconstruct: current file is union) tail:"; tail -5 ~/nf-consumer-ee1591/builds/demo120/test3.mjs
echo "line counts: base=$(wc -l < /tmp/c1591-xs1base-test3.mjs) prod=$(wc -l < /tmp/c1591-xs1prod/test3.mjs) union=$(wc -l < ~/nf-consumer-ee1591/builds/demo120/test3.mjs)"
echo "=== DIAG DONE ==="
