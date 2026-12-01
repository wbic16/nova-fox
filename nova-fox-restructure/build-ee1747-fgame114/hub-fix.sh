#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
python3 /tmp/hub-edit-world.py
# label honesty in the two strengthened pins
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs"); s = p.read_text()
s = s.replace("strike recoil carried by the settle never puts the body in geometry", "strike recoil, carried by the fight's next integrations, never puts the body in geometry")
s = s.replace("stage ${sx},${sy} vx=1.5: ${w}", "stage ${sx},${sy} vx=ceiling: ${w}")
p.write_text(s); print("labels fixed")
PY
node --check world.js && echo "world syntax OK"
node --check test3.mjs && echo "test syntax OK"
python3 build3.py > /tmp/build-fix.log 2>&1; echo "build_exit=$?"
python3 build3.py --lite > /tmp/build-lite-fix.log 2>&1; echo "build_lite_exit=$?"
tail -2 /tmp/build-fix.log; tail -2 /tmp/build-lite-fix.log
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "== full unit suite on FIXED world.js =="
node test3.mjs > /tmp/unit-fixed.log 2>&1; echo "unit_exit=$?"
tail -2 /tmp/unit-fixed.log
grep -n "fgame114" /tmp/unit-fixed.log | head -25
grep -n "FAIL" /tmp/unit-fixed.log | head -20
