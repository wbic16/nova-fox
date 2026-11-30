#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("test3.mjs"); s = p.read_text()
anchor = '  SCHEME_PREF_KEY, schemeFromPref, schemeFromLegacy, isScheme,'
if 'import {\n  SCHEME_PREF_KEY' not in s and s.count(anchor) == 1:
    s = s.replace(anchor, 'import {\n' + anchor, 1)
    p.write_text(s); print("test3.mjs: scheme import opening restored")
else:
    print("test3.mjs: scheme import already well-formed")
EOF
for f in game3.js test3.mjs cdp_test3.mjs scheme.js; do node --check $f || echo "SYNTAX FAIL: $f"; done
python3 -m py_compile build3.py && echo PY-OK
python3 build3.py
node test3.mjs 2>&1 | tail -1
node test3.mjs 2>&1 | grep '^FAIL' | head -8
