#!/bin/bash
set +e
cd ~/nf-repo/builds/demo114 || exit 9
echo "=== spawn 2385,2470 ==="; sed -n '2385,2470p' world.js
echo "=== spit 2575,2600 ==="; sed -n '2575,2600p' world.js
echo "=== rises 3500,3530 ==="; sed -n '3500,3530p' world.js
echo "=== scar 2520,2560 ==="; sed -n '2520,2560p' world.js
echo "=== game hurt/morph 360,410 ==="; sed -n '360,410p' game3.js
echo "=== game eye+mesh pillar 4830,4860 ==="; sed -n '4830,4860p' game3.js
echo "=== mesh pillar 5030,5135 ==="; sed -n '5030,5140p' game3.js
echo "=== test pillar full 7950,8230 ==="; sed -n '7950,8230p' test3.mjs
