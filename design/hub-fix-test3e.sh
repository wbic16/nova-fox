#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("test3.mjs"); s = p.read_text()
anchor = '''      html.includes('id="banter-line"') && html.includes("banterEvent"));
  }
// --- control schemes: preference, flip, variants (demo19) ------------'''
assert s.count(anchor) == 1
s = s.replace(anchor, '''      html.includes('id="banter-line"') && html.includes("banterEvent"));
  }
}
// --- control schemes: preference, flip, variants (demo19) ------------''', 1)
p.write_text(s); print("banter block outer close restored at scheme seam")
EOF
node --check test3.mjs && echo SYNTAX-OK
node test3.mjs 2>&1 | tail -1
node test3.mjs 2>&1 | grep '^FAIL' | head -8
