#!/bin/bash
set +e
echo "=== CONFLICT INSPECT (first F98 attempt, base=demo145 onto fresh demo148) ==="
grep -n '^<<<<<<<\|^|||||||\|^=======\|^>>>>>>>' /tmp/c1645/conflict-f98-test3.mjs | head -10
awk '/^<<<<<<</{f=1} f{print NR": "$0} /^>>>>>>>/{exit}' /tmp/c1645/conflict-f98-test3.mjs | head -30
echo "..."
grep -c 'F-GAME-52' /tmp/c1645/conflict-f98-test3.mjs; grep -c 'F-GAME-98' /tmp/c1645/conflict-f98-test3.mjs
echo "=== INSPECT DONE ==="
