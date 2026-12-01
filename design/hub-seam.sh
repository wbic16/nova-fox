#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
sed -n '1620,1660p' demo24/world.js
echo '=== tails ==='
tail -5 demo20/world.js; echo '--- demo13 tail:'; tail -5 demo13/world.js; echo '--- demo5 tail:'; tail -5 demo5/world.js
