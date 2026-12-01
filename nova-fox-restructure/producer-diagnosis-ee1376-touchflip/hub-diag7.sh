#!/bin/bash
set +e
echo "=== tuning world diff: transit/rift/player-movement/speed keywords ==="
grep -n "transit\|rift\|playerSpeed\|walk\|moveSpeed\|SPEED\|velocity" /tmp/nf1376/world.diff | head -40
echo "=== all world diff hunks summary lines (+/- code, no test) ==="
grep -E "^[+-]" /tmp/nf1376/world.diff | grep -vE "^(\+\+\+|---)" | grep -E "export const|function|if \(|steps|heading|_monsterStep|_turnMonster|aim" | head -100
echo "=== sections between nova return (line ~891 in cdp) and touch: check names from console59 in order ==="
sed -n '100,170p' /tmp/nf1376/console59.txt
echo "=== cdp lines 900-1370: teleport / position resets ==="
cd ~/nf-repo/builds/demo73 && sed -n '900,1370p' cdp_test3.mjs | grep -n "teleport\|walkThrough\|crossHome\|key(\"1\"\|state.pos\|respawn\|dead" | head -60
