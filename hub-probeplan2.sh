#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== banter-line / guide narration checks in cdp ==='
grep -n 'banter-line\|lastGuideBeat\|narration' cdp_test3.mjs | head -14
echo '=== speedrun section 1598-1650 ==='
sed -n '1598,1650p' cdp_test3.mjs
echo '=== idea section 1690-1760 ==='
sed -n '1690,1760p' cdp_test3.mjs
