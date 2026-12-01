#!/bin/bash
set +e
W=/tmp/w159.js
echo "=== monsterVisible ==="
L=$(grep -n "monsterVisible" $W | head -3); echo "$L"
L1=$(grep -n "monsterVisible(" $W | grep -v "this.monsterVisible\|=.*monsterVisible" | head -1 | cut -d: -f1)
grep -n "monsterVisible(m)" $W | head -5
for ln in $(grep -n "monsterVisible" $W | cut -d: -f1 | head -4); do echo "--- around $ln ---"; sed -n "$((ln-3)),$((ln+18))p" $W; done
echo "=== FAMILIAR_RANGE / aggro set ==="
grep -n "FAMILIAR_RANGE\|aggro = \|aggro=true\|\.aggro =" $W | head -30
echo "=== DIAG10 DONE ==="
