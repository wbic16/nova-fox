#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
echo '=== the failing check in demo24/cdp_scheme_test.mjs ==='
grep -n -B4 -A8 "move panel's letters" demo24/cdp_scheme_test.mjs
echo '=== Joy N-03 AWEF text (NARRATION.md) ==='
grep -n -A3 'N-03-AWEF' demo24/NARRATION.md | head -8
echo '=== MOVE_LINES in demo24 game3 ==='
grep -n 'MOVE_LINES' demo24/game3.js | head -3
sed -n "$(grep -n 'const MOVE_LINES' demo24/game3.js | cut -d: -f1),+4p" demo24/game3.js
