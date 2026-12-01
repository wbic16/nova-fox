#!/bin/bash
TOKEN=$(sudo sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt | head -1 | tr -d '\r')
echo "--- full job basics:"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e-demo34/api/json?tree=buildable,color,description" | head -c 300; echo
curl -s -o /dev/null -w 'buildWithParameters http:%{http_code}\n' -u "builders:$TOKEN" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo34/buildWithParameters
A=~/nf-env/areas/demo33/engine/integration
wc -c $A/game3.js $A/world.js $A/economy.js
echo "--- pocket/kaleidoscope/warp remnants in game3.js:"
grep -n 'kaleido\|pocket\|warpStreak\|streakField\|fovPunch\|POCKET' $A/game3.js | head -20
echo "--- in world.js:"
grep -n 'kaleido\|pocket\|POCKET' $A/world.js | head -10
