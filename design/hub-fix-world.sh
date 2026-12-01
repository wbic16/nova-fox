#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("world.js"); s = p.read_text()
anchor = "// ---------- the world, written out: a .phext copy (2026-11-26) -----"
assert s.count(anchor) == 1
s = s.replace(anchor, "}\n" + anchor, 1)
p.write_text(s); print("class-close brace restored at the trail/implode seam")
EOF
node --check game3.js && node --check test3.mjs && node --check cdp_test3.mjs && echo SYNTAX-OK
node test3.mjs 2>&1 | tail -1
