#!/bin/bash
set +e
echo "=== _playerCell hunk in world.diff ==="
grep -n "_playerCell" /tmp/nf1376/world.diff
awk '/_playerCell/{print NR": "$0}' /tmp/nf1376/world.diff | head
sed -n '250,330p' /tmp/nf1376/world.diff
echo "=== ensureTunnelsForLink / tunnel bore placement ==="
cd ~/nf-repo/builds/demo73
grep -n "ensureTunnelsForLink\|noteRiftLink\|tunnel" world.js | head -30
grep -n "ensureTunnelsForLink" game3.js | head
