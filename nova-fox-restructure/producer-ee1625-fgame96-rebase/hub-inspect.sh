#!/bin/bash
set +e
echo "=== INSPECT test3 conflict structure ==="
echo "--- merged test3 total lines: $(wc -l < /tmp/ee1625/merged-test3.mjs)"
sed -n '9040,9360p' /tmp/ee1625/merged-test3.mjs | cat -n | sed 's/^/M+9039 /'
echo "=== other (demo130) F96 block region ==="
grep -n "F-GAME-96\|F-GAME-95" /tmp/ee1625/other-test3.mjs | head -40
echo "=== current (demo137) F95/F96/F93/F94/PRESENCE markers ==="
grep -n "F-GAME-95\|F-GAME-96\|F-GAME-93\|F-GAME-94\|PRESENCE FIX" /tmp/ee1625/current-test3.mjs | head -60
echo "=== base F95/F96 markers ==="
grep -n "F-GAME-95\|F-GAME-96" /tmp/ee1625/base-test3.mjs | head
echo "=== EOF tails: last 15 lines each ==="
for f in base other current; do echo "--- $f tail ---"; tail -15 /tmp/ee1625/$f-test3.mjs; echo "--- $f EOF block headers near end ---"; grep -n "F-GAME-9\|PRESENCE" /tmp/ee1625/$f-test3.mjs | tail -10; done
