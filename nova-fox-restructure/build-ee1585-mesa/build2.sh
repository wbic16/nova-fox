#!/bin/bash
set +e
cd ~/nf-repo/builds/demo116 || exit 9
cp /tmp/edit.py-ee1585 /tmp/edit.py; cp /tmp/mesa-test-fragment.js-ee1585 /tmp/frag.js
python3 /tmp/edit.py; echo "edit_exit=$?"
python3 - <<'PYEOF'
import pathlib
p = pathlib.Path("test3.mjs"); s = p.read_text()
old = "pillarRises, FLICKER_BURST_TICKS"
assert s.count(old) == 1, s.count(old)
s = s.replace(old, "pillarRises, mesaRises, FLICKER_BURST_TICKS")
frag = pathlib.Path("/tmp/frag.js").read_text()
anchor = "// =====================================================================\n// A2-MOVE"
assert s.count(anchor) == 1, s.count(anchor)
s = s.replace(anchor, frag + "\n\n" + anchor)
p.write_text(s)
print("test3.mjs insert ok")
PYEOF
echo "insert_exit=$?"
node --check world.js && echo check_world_ok
node --check game3.js && echo check_game_ok
node --check test3.mjs && echo check_test_ok
diff -q ../demo114/build3.py build3.py && echo build3_identical
sha256sum ../demo114/build3.py build3.py
python3 build3.py > /tmp/build116.log 2>&1; echo "build_exit=$?"
cat /tmp/build116.log
sha256sum index.html; wc -c index.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "mesa" index.html
