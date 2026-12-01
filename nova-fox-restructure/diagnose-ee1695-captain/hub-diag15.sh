#!/bin/bash
set +e
W=/tmp/w159.js
echo "=== _monsterEnterable + _monsterPassable (2860-2960) ==="
sed -n '2860,2960p' $W
echo "=== DIAG15 DONE ==="
