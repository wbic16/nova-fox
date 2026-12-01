#!/bin/bash
A=~/nf-env/areas/demo33/engine/integration
echo "== LS keys in game3 =="
grep -n 'LS.set(\|LS.get(' $A/game3.js | head -30
echo "== world.js: override storage + serialize =="
grep -n 'overrides\|serialize\|toJSON\|restore' $A/world.js | head -30
echo "== game3 boot: subspace construction =="
grep -n 'new Subspace\|loadWorld\|fromPhext\|implode\|explode' $A/game3.js | head -15
