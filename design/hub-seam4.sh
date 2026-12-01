#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
echo '=== demo24 test3 tail ==='
tail -8 demo24/test3.mjs
echo '=== demo22 test3 tail ==='
tail -8 demo22/test3.mjs
echo '=== demo24: narration section header + preceding lines ==='
grep -n 'NARRATION (demo22)\|narration wiring\|JOY (demo22)\|demo22' demo24/test3.mjs | head -4
N=$(grep -n 'demo22' demo24/test3.mjs | head -1 | cut -d: -f1); sed -n "$((N-12)),$((N+2))p" demo24/test3.mjs
