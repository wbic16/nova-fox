#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("test3.mjs"); s = p.read_text()
anchor = '    game.includes("GUARDIAN_LEASH"));\n// =====================================================================\n// THE ESC MENU (demo13, 2026-11-26)'
assert s.count(anchor) == 1
s = s.replace(anchor, '    game.includes("GUARDIAN_LEASH"));\n}\n\n// =====================================================================\n// THE ESC MENU (demo13, 2026-11-26)', 1)
p.write_text(s); print("strike block close restored")
EOF
node --check test3.mjs && node --check cdp_test3.mjs && echo SYNTAX-OK
node test3.mjs 2>&1 | tail -1
