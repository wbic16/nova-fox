#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
grep -n 'schemeBeatId\|linesAwef\|Controls:' demo19/test3.mjs demo19/cdp_scheme_test.mjs | head -12
echo '=== demo24 page3: splash scheme button present? ==='
grep -n 'btn-scheme-splash' demo24/page3.html demo24/game3.js | head -4
echo '=== demo19 game3 glue refs in merged demo24 (outside conflicts) ==='
grep -n 'resolveScheme\|SCHEME_PREF_KEY\|setScheme' demo24/game3.js | head -8
