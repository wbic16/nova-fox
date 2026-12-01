#!/bin/bash
set +e
cd ~/nf-repo/builds/demo102 || exit 1
ls
echo "=== files ==="
ls *.js *.mjs 2>/dev/null; ls js 2>/dev/null | head
# world code may be in index.html or separate; find _guardianTick
grep -rn "_guardianTick" --include="*.js" --include="*.html" . | head -20
grep -rn "monsterVisible" --include="*.js" --include="*.html" . | head -20
echo "=== locate source file ==="
for f in index.html world.js game3.js game.js; do [ -f "$f" ] && echo "$f $(wc -c < $f) guardianTick=$(grep -c _guardianTick $f) monsterVisible=$(grep -c monsterVisible $f)"; done
SRC=index.html
grep -q "_guardianTick" world.js 2>/dev/null && SRC=world.js
echo "SRC=$SRC"
echo "=== _guardianTick ==="
ln=$(grep -n "_guardianTick" $SRC | head -2); echo "$ln"
L=$(grep -n "function _guardianTick\|_guardianTick =" $SRC | head -1 | cut -d: -f1); [ -z "$L" ] && L=$(grep -n "_guardianTick" $SRC | head -1 | cut -d: -f1); echo "tick_line=$L"; sed -n "$((L-5)),$((L+120))p" $SRC | awk -v s=$((L-5)) '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== monsterVisible ==="
L=$(grep -n "function monsterVisible\|monsterVisible =" $SRC | head -1 | cut -d: -f1); echo "mv_line=$L"; sed -n "$((L-5)),$((L+80))p" $SRC | awk -v s=$((L-5)) '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== familiarSeen ==="
grep -n "familiarSeen\|function.*[Ff]amiliar" $SRC | head -20
L=$(grep -n "function familiarSeen\|familiarSeen =" $SRC | head -1 | cut -d: -f1); if [ -n "$L" ]; then sed -n "$((L-5)),$((L+60))p" $SRC | awk -v s=$((L-5)) '{printf "%d: %s\n", s+NR-1, $0}'; fi
echo "=== boss state field usages ==="
grep -n "boss\.state\|boss?.state\|\.boss =" $SRC | head -60
echo "=== engaged assignments ==="
grep -n "engaged = \|engaged=true\|engaged = true\|\.engaged" $SRC | head -60
echo "=== guardian interval / 650 ==="
grep -n "650\|setInterval.*guardian\|guardianTick" $SRC | head -30
echo "=== DONE ==="
