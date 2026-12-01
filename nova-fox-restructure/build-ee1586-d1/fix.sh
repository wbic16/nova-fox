#!/bin/bash
set -e
cd /home/wbic16/nf-d1-ee1586/builds/demo115
echo "--- build3 stamp context ---"
sed -n '135,150p' build3.py
sed -n '375,392p' build3.py
python3 - <<'PYEOF'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text(encoding="utf-8")
old = 'const fnSrc = fnAt >= 0 ? d1Game.slice(fnAt, d1Game.indexOf("}", fnAt) + 1) : "";'
new = 'const fnSrc = fnAt >= 0 ? d1Game.slice(fnAt, d1Game.indexOf("\\n}", fnAt) + 2) : "";'
assert t.count(old) == 1, t.count(old)
p.write_text(t.replace(old, new), encoding="utf-8")
print("extraction fixed")
PYEOF
node test3.mjs 2>&1 | tail -4
