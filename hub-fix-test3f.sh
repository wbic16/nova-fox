#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("test3.mjs"); s = p.read_text()
anchor = '''  check("scheme: both N-03 variants are embedded in the built file",
    html.includes('"N-03-WASD"') && html.includes('"N-03-AWEF"'));
// --- player ideas (demo8): the telling door's chart lines ----------------------'''
assert s.count(anchor) == 1
s = s.replace(anchor, '''  check("scheme: both N-03 variants are embedded in the built file",
    html.includes('"N-03-WASD"') && html.includes('"N-03-AWEF"'));
}
// --- player ideas (demo8): the telling door's chart lines ----------------------''', 1)
p.write_text(s); print("scheme block close restored at ideas seam")
EOF
node --check test3.mjs && echo SYNTAX-OK
node test3.mjs 2>&1 | tail -1
node test3.mjs 2>&1 | grep '^FAIL' | head -8
