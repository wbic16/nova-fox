#!/bin/bash
set +e
cd ~/nf-moss-ee1608/builds/demo127 || exit 9
python3 /tmp/edit-ee1608.py . 2>&1 | tee /tmp/edit-ee1608.out
[ ${PIPESTATUS[0]} -ne 0 ] && { echo EDIT_FAILED; exit 1; }
python3 - <<'PYEOF'
frag = open("/tmp/moss-fragment.js", encoding="utf8").read()
src = open("test3.mjs", encoding="utf8").read()
banner = "// =====================================================================\n// A2-MOVE (Build 42 Attempt 2"
assert src.count(banner) == 1, "banner anchor not unique"
src = src.replace(banner, frag.rstrip("\n") + "\n\n\n" + banner)
open("test3.mjs", "w", encoding="utf8").write(src)
print("FRAGMENT INSERTED, fragment checks:", frag.count('check("'))
PYEOF
echo "=== node --check ==="
node --check world.js && echo WORLD_OK
node --check game3.js && echo GAME3_OK
node --check test3.mjs && echo TEST3_OK
echo "=== line counts (demo126 -> demo127) ==="
wc -l ../demo126/world.js world.js ../demo126/game3.js game3.js ../demo126/test3.mjs test3.mjs
echo "=== build3.py untouched? ==="
sha256sum ../demo126/build3.py build3.py
echo "=== untouched pins ==="
grep -c 'kind === "moss") return' world.js || true
grep -n 'const range = ' world.js
grep -n 'MONSTER_ACCEL = ' world.js
