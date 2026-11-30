#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("test3.mjs"); s = p.read_text()
anchor = '  IDEA_TITLE_MAX, IDEA_BODY_MAX, IDEA_LIMITS,'
if 'import {\n  IDEA_TITLE_MAX' not in s and s.count(anchor) == 1:
    s = s.replace(anchor, 'import {\n' + anchor, 1)
    p.write_text(s); print("test3.mjs: ideas import opening restored")
else:
    print("test3.mjs: ideas import already well-formed")
EOF
for f in game3.js test3.mjs cdp_test3.mjs ideas.js; do node --check $f || echo "SYNTAX FAIL: $f"; done
python3 -m py_compile build3.py && echo PY-OK
grep -o 'ideaCoord: "[^"]*"' game3.js
python3 build3.py
node test3.mjs 2>&1 | tail -1
node test3.mjs 2>&1 | grep '^FAIL' | head -8
