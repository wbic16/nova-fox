#!/bin/bash
# F-GAME-52 coordinator verification 2 — seams read-back + independent unit run
cd ~/nf-portal52 || exit 1
echo "=== branch log (expect ab70eeb + 7825b2c on 2089be0) ==="
git log --oneline -3
git status --porcelain | wc -l
cd builds/demo83 || exit 1
echo "=== chordTarget portal returns ==="
grep -n "realmId: \"blade-guide\"\|realmId: \"jenny-codex\"" world.js | head -6
echo "=== rise guard ==="
grep -c "player.realmId !== \"blade-guide\"" world.js
echo "=== doCross conversion ==="
grep -n "type: \"realm\", realmId: target.realmId" game3.js | head -3
echo "=== REALMS entries ==="
grep -c "id: \"blade-guide\"\|id: \"jenny-codex\"" world.js
echo "=== NF_SHIP_EE count in index.html ==="
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "=== unit suite (independent re-run) ==="
node test3.mjs 2>&1 | tail -3
