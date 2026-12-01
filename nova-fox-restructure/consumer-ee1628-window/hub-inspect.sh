#!/bin/bash
set +e
echo "=== F52 test3.mjs conflict region (from /tmp/c1628-merged-F52-test3.mjs) ==="
grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/c1628-merged-F52-test3.mjs
awk '/^<<<<<<</{p=1} p{print NR": "$0} /^>>>>>>>/{p=0}' /tmp/c1628-merged-F52-test3.mjs | head -80
echo "=== context: lines just before conflict in merged file ==="
S=$(grep -n '^<<<<<<<' /tmp/c1628-merged-F52-test3.mjs | head -1 | cut -d: -f1)
sed -n "$((S-6)),$((S-1))p" /tmp/c1628-merged-F52-test3.mjs
echo "=== consumer tree state ==="
cd ~/nf-consumer-ee1628/builds/demo141 || exit 1
ls music.js && wc -c music.js world.js game3.js test3.mjs build3.py
grep -c "arrivalLineFor" world.js game3.js test3.mjs; echo "(0 expected in world/test after F52 rollback; game3 rolled back too)"
echo "=== INSPECT DONE ==="
