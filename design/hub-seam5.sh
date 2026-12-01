#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
grep -n 'speedrun' demo24/test3.mjs | head -4
N=$(grep -n 'SPEEDRUN\|speed runs (demo16)\|the run, its recording' demo24/test3.mjs | head -1 | cut -d: -f1)
echo "section near line $N"
sed -n "$((N-10)),$((N+3))p" demo24/test3.mjs
echo '=== demo16 test3 tail ==='
tail -4 demo16/test3.mjs
echo '=== demo24 test3 tail ==='
tail -4 demo24/test3.mjs
