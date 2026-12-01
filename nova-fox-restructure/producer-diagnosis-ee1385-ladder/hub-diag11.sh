#!/bin/bash
set +e
for bn in 59 61 62 64 65 66; do
  [ -f /tmp/nf1385/console-$bn.txt ] || { TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$bn/consoleText" > /tmp/nf1385/console-$bn.txt; }
  echo "--- build $bn daily/prize/place lines ---"
  grep -n -i -E "daily|prize|place of the day" /tmp/nf1385/console-$bn.txt | head -10
done
cd ~/nf-repo || exit 1
echo "=== playerName generation game3 demo77 ==="
grep -n -E "playerName|fox-" builds/demo77/game3.js | head -30
echo "=== dailyPocket origin: world.js dailyPocket full ==="
grep -n "dailyPocket" builds/demo77/world.js | head; sed -n '3755,3772p' builds/demo77/world.js
echo "=== EE1333 log entry ==="
grep -n "EE 1333" ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md | head -3
