#!/bin/bash
set +e
cd /tmp/nf178 || { echo "run investigate1 first"; exit 1; }
echo "=== strikeMonster death branch world.js ==="
grep -n "strikeMonster" world.js | head
awk '/strikeMonster\(/{found=NR} END{}' world.js
grep -n "BLOCK.SCAR\|log(\"scar\"\|log('scar'" world.js | head -n 30
echo "--- death branch context ---"
LN=$(grep -n "m.alive = false" world.js | head -1 | cut -d: -f1); echo "alive_false_line=$LN"
sed -n "$((LN-25)),$((LN+15))p" world.js
echo "=== inscription log / book machinery ==="
grep -n "inscription\|this.log\b\|log(kind\|log(type\|_log\b" world.js | head -n 60
grep -n "\"book\"\|the book\|Book\b\|ledger" world.js game3.js | head -n 60
echo "=== log( call sites world.js ==="
grep -n "    log(\|\.log(\|log(\"" world.js | head -n 80
echo "=== scar naming / nativeRealm / abroad ==="
grep -n "nativeRealmId\|scar" world.js | head -n 60
echo "=== game3 book/log scroll writes (BACKEND coords) ==="
grep -n "logCoord\|BACKEND = \|Coord:" game3.js | head -n 40
grep -n "scar" game3.js | head -n 40
grep -n "scar" test3.mjs | head -n 40
echo "=== drops ==="
grep -n -i "\bdrop" world.js | head -n 30
echo "=== END2 ==="
