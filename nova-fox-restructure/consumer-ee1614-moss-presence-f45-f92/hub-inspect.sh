#!/bin/bash
set +e
echo "=== HUM test3.mjs CONFLICT INSPECTION ==="
F=/tmp/c1614-merged-HUM-test3.mjs
echo "merged_bytes=$(wc -c < $F) merged_lines=$(wc -l < $F)"
grep -n '^<<<<<<<\|^=======\|^>>>>>>>' $F
echo "--- conflict region with context (30 lines around) ---"
START=$(grep -n '^<<<<<<<' $F | head -1 | cut -d: -f1)
echo "conflict_start_line=$START total_lines=$(wc -l < $F)"
sed -n "$((START-15)),$((START+120))p" $F | cat -n | head -160
echo "--- tail of merged file after >>>>>>> ---"
END=$(grep -n '^>>>>>>>' $F | tail -1 | cut -d: -f1)
echo "conflict_end_line=$END"
sed -n "${END},$((END+10))p" $F
echo "--- compare: current tree test3 tail, hum other tail, moss base tail ---"
cd ~/nf-consumer-ee1614/builds/demo131 || exit 1
echo "current_lines=$(wc -l < test3.mjs)"; tail -5 test3.mjs
echo "hum_other_lines=$(wc -l < /tmp/c1614-hum/test3.mjs)"; tail -5 /tmp/c1614-hum/test3.mjs
echo "mossbase_lines=$(wc -l < /tmp/c1614-mossbase/test3.mjs)"; tail -5 /tmp/c1614-mossbase/test3.mjs
echo "=== INSPECT DONE ==="
