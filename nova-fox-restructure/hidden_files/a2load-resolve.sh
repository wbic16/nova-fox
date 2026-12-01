#!/bin/bash
set -u
cd ~/nf-a2-load/builds/demo69 || exit 1
echo "=== conflict region ==="
grep -n '^<<<<<<<\|^=======\|^>>>>>>>' test3.mjs
START=$(grep -n '^<<<<<<<' test3.mjs | cut -d: -f1)
END=$(grep -n '^>>>>>>>' test3.mjs | cut -d: -f1)
sed -n "$((START-3)),$((END+3))p" test3.mjs | cut -c1-110
