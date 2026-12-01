#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
sed -n '5815,5918p' test3.mjs
echo "=== spit range tests ==="; grep -n "spit.*range\|range.*spit\|spit reaches\|spit.*11\|at range 1" test3.mjs | head -15
echo "=== guard glance surface test ==="; grep -n "guard.*glance\|glances" test3.mjs | head -15
echo "=== snare standard surface test ==="; grep -n "snare" test3.mjs | head -30
