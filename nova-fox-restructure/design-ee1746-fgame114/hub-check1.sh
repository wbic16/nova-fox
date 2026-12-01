#!/bin/bash
set +e
echo "date=$(date -Is)"
NOW=$(date +%s); echo "EE=$(( (NOW - 1795327200) / 420 + 1 ))"
cd ~/nf-repo || { echo "ERROR cd nf-repo"; exit 1; }
echo "pwd=$(pwd)"
echo "=== HEAD ==="
git fetch origin 2>&1 | tail -3
echo "origin_exo=$(git rev-parse origin/exo)"
echo "head=$(git rev-parse HEAD)"
echo "expected=bc23c7f4084f6b8337b18ef0a492a20492f23f92"
echo "match_expected=$([ "$(git rev-parse origin/exo)" = "bc23c7f4084f6b8337b18ef0a492a20492f23f92" ] && echo YES || echo NO)"
echo "lsremote=$(git ls-remote origin exo)"
echo "=== TREES ==="
ls -d builds/demo170 builds/demo* 2>/dev/null | tail -20
ls builds/demo170 2>/dev/null | head -40
echo "=== FILES in demo170 (find world/test) ==="
find builds/demo170 -maxdepth 3 -name 'world.js' -o -maxdepth 3 -name 'test3.mjs' -o -maxdepth 3 -name 'game3.js' 2>/dev/null
# also check repo root layout
ls *.js *.mjs 2>/dev/null | head -40
find . -maxdepth 2 -name 'world.js' 2>/dev/null | head -20
W=$(find builds/demo170 -name 'world.js' 2>/dev/null | head -1)
echo "WORLD=$W"
if [ -n "$W" ]; then wc -l "$W"; fi
T=$(find builds/demo170 -name 'test3.mjs' 2>/dev/null | head -1)
echo "TEST=$T"; [ -n "$T" ] && wc -l "$T"
G=$(find builds/demo170 -name 'game3.js' 2>/dev/null | head -1)
echo "GAME=$G"; [ -n "$G" ] && wc -l "$G"
echo "=== _monsterPassable / _monsterMove defs+callers in world.js ==="
grep -n "_monsterPassable\|_monsterMove\|monsterPassable\|monsterMove" "$W"
echo "=== all files grep those symbols ==="
grep -rn "_monsterPassable\|_monsterMove" builds/demo170 --include='*.js' --include='*.mjs' 2>/dev/null | head -100
