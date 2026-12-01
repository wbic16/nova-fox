#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
echo '=== demo24 test3 lines 1400-1445 ==='
sed -n '1400,1445p' demo24/test3.mjs
echo '=== demo20 test3: last appended section end ==='
grep -n 'strike hint' demo20/test3.mjs | head -3
echo '=== demo13 test3: phext block start ==='
sed -n '955,970p' demo13/test3.mjs
