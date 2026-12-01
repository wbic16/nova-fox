#!/bin/bash
set +e
G=/tmp/g159.js; W=/tmp/w159.js
echo "=== state.realm assignments in game3.js ==="
grep -n "state.realm = \|state.realm=\|realm: state.realm\|realmId: state.realm" $G | head -20
echo "=== how sub.tick is called in game3.js ==="
grep -n "sub.tick(\|\.tick({" $G | head -10
echo "=== guardian spawn realm (world.js ~2050-2065) ==="
sed -n '2050,2065p' $W
echo "=== DUNGEON def ==="
sed -n '450,470p' $W
echo "=== DIAG21 DONE ==="
