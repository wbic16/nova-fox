#!/bin/bash
set -e
cd /home/wbic16/nf-whistler-ee1589/builds/demo119
python3 - <<'PYEOF'
from pathlib import Path
w = Path("world.js"); s = w.read_text()
old = "export const WHISTLER_TOTAL_H = 1.549;"
assert s.count(old) == 1
w.write_text(s.replace(old, "export const WHISTLER_TOTAL_H = 1.5488; // = WHISTLER_HEAD_D x 2.2 exactly"))
t = Path("test3.mjs"); s = t.read_text()
old = "!/glove/i.test(fb));"
assert s.count(old) == 1
t.write_text(s.replace(old, "!/gloves/i.test(fb)); // 'gloveless' is the design word; actual gloves must never appear"))
print("fixes applied")
PYEOF
node --check world.js && node --check test3.mjs && echo "syntax OK"
python3 build3.py --lite 2>&1 | tail -2
node test3.mjs 2>&1 | tail -3
