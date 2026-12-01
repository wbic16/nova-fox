#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
echo "=== stepJoy 5390-5480 ==="; sed -n '5390,5480p' game3.js
echo "=== stepWaypoint ==="; grep -n "stepWaypoint\|waypoint" game3.js | head -60
sed -n '5340,5400p' game3.js
echo "=== session scope ==="; grep -n "sessionStorage\|SESSION\|new session\|bootId\|session" game3.js world.js | head -60
echo "=== takeLoginToken ==="; sed -n '2210,2270p' game3.js
grep -n "np_token\|verify\|game-login\|ssoLoginUrl" *.js | head -60
