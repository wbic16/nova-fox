#!/bin/bash
cd ~/nf-repo || exit 1
D=builds/demo80
echo "=== BARROW: phext package context (python, 120 chars each side) ==="
python3 - "$D/assets/1405/nova-fox.phext" <<'PY'
import sys
data = open(sys.argv[1], encoding="utf-8", errors="replace").read()
i = data.find("Barrow")
print(repr(data[max(0, i-120):i+120]) if i >= 0 else "not found")
PY
echo "=== BARROW: split display in game3.js ==="
sed -n '12110,12140p' $D/game3.js
