#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("test3.mjs"); s = p.read_text()
anchor = """    html.includes('state.scheme === "AWEF" ? "N-03-AWEF" : "N-03-WASD"'));
// --- speedrun mode (demo16)"""
assert s.count(anchor) == 1
s = s.replace(anchor, """    html.includes('state.scheme === "AWEF" ? "N-03-AWEF" : "N-03-WASD"'));
}
// --- speedrun mode (demo16)""", 1)
p.write_text(s); print("narration block close restored at speedrun seam")
EOF
node --check test3.mjs && echo SYNTAX-OK
node test3.mjs 2>&1 | tail -1
node test3.mjs 2>&1 | grep '^FAIL' | head -8
