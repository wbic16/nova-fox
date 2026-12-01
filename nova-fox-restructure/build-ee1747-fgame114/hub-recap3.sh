#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
python3 - <<'PY'
import pathlib
t = pathlib.Path("test3.mjs"); u = t.read_text()
old = "        for (const [sx, sy] of [[24, 15], [28, 17]]) {\n          const { s, g } = stage114(hp, sx, sy);\n          g.vx = MONSTER_SPEED_CEILING;"
new = "        for (const [sx, sy] of [[25, 15], [29, 17]]) {\n          const { s, g } = stage114(hp, sx, sy);\n          g.vx = MONSTER_SPEED_CEILING;"
assert u.count(old) == 1; u = u.replace(old, new)
t.write_text(u); print("settle staging moved one cell closer (both body-legal cells)")
PY
node --check test3.mjs && echo "test syntax OK"
echo "== PRE-FIX run with final pins (world.js is currently demo170's) =="
node test3.mjs > /tmp/unit-recap3-prefix.log 2>&1; echo "unit_prefix_exit=$?"
tail -2 /tmp/unit-recap3-prefix.log
grep -n "fgame114" /tmp/unit-recap3-prefix.log | grep -v "  ok" || true
grep -c "FAIL" /tmp/unit-recap3-prefix.log
grep -n "FAIL" /tmp/unit-recap3-prefix.log | grep -v fgame114 || echo "no non-fgame114 FAILs"
