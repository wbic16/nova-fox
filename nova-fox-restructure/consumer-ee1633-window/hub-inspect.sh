#!/bin/bash
set +e
echo "=== F98 test3.mjs conflict region (from /tmp/c1633-merged-F98-test3.mjs) ==="
grep -n '^<<<<<<<\|^=======\|^>>>>>>>' /tmp/c1633-merged-F98-test3.mjs
awk '/^<<<<<<</{p=1} p{print NR": "$0} /^>>>>>>>/{p=0}' /tmp/c1633-merged-F98-test3.mjs | head -60
echo "=== context before conflict ==="
S=$(grep -n '^<<<<<<<' /tmp/c1633-merged-F98-test3.mjs | head -1 | cut -d: -f1)
sed -n "$((S-6)),$((S-1))p" /tmp/c1633-merged-F98-test3.mjs
echo "=== consumer tree state after F98 rollback ==="
cd ~/nf-consumer-ee1633/builds/demo143 || exit 1
grep -c "isTypingTarget" game3.js test3.mjs; echo "(0 expected after whole rollback)"
grep -c "arrivalLineFor" world.js game3.js test3.mjs
wc -c world.js game3.js test3.mjs build3.py
echo "=== INSPECT DONE ==="
