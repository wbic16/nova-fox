#!/bin/bash
set +e
echo "=== TEST3 CONFLICT RAW ==="
sed -n '13200,13445p' /tmp/ee1624/merged-test3.mjs | cat -n | head -260
echo "=== OTHER FILE around 12820-12840 and its XS-2 end ==="
grep -n "XS-2\|melt-cue\|F-GAME-93\|F1 aggro" /tmp/ee1624/other-test3.mjs | head -20
sed -n '12800,12845p' /tmp/ee1624/other-test3.mjs
echo "=== CURRENT FILE PRESENCE/F93 boundary ==="
sed -n '13260,13341p' /tmp/ee1624/current-test3.mjs
echo "=== INSPECT2 DONE ==="
