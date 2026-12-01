#!/bin/bash
set +e
cd ~/nf-repo || exit 1
REF=origin/exo
echo "ref_head=$(git rev-parse $REF)"
echo "=== ship/consumer clones ==="
for d in ~/nf-ship-ee1743 ~/nf-consumer-ee1742; do echo "-- $d"; (cd "$d" 2>/dev/null && git rev-parse HEAD 2>&1; git rev-parse origin/exo 2>&1; ls builds/demo170/world.js builds/demo170/test3.mjs builds/demo170/game3.js 2>&1; wc -l builds/demo170/world.js builds/demo170/test3.mjs builds/demo170/game3.js 2>&1); done
echo "=== demo170 ls-tree ==="
git ls-tree --name-only $REF builds/demo170/ | head -60
echo "=== sizes via cat-file ==="
for f in world.js game3.js test3.mjs; do echo "$f bytes=$(git cat-file -s $REF:builds/demo170/$f 2>&1) lines=$(git show $REF:builds/demo170/$f 2>/dev/null | wc -l)"; done
echo "=== git grep monsterPassable/Move on REF ==="
git grep -n "_monsterPassable\|_monsterMove" $REF -- builds/demo170/ | head -100
echo "=== git grep counts test ==="
echo "test_monsterPassable=$(git show $REF:builds/demo170/test3.mjs | grep -c _monsterPassable)"
echo "test_monsterMove=$(git show $REF:builds/demo170/test3.mjs | grep -c _monsterMove)"
echo "test_guardian=$(git show $REF:builds/demo170/test3.mjs | grep -c guardian)"
echo "world_guardian=$(git show $REF:builds/demo170/world.js | grep -c guardian)"
