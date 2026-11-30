#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
python3 - <<'EOF'
from pathlib import Path
p = Path("cdp_test3.mjs"); s = p.read_text()
old = 'const wp = await evalJs("(() => { const r = NOVA_FOX3.worldPhext();'
assert s.count(old) == 1
s = s.replace(old, 'const wpMenu = await evalJs("(() => { const r = NOVA_FOX3.worldPhext();', 1)
old2 = 'wp.scrolls >= 13 && wp.genesis === true, `${wp.scrolls} scrolls`);'
assert s.count(old2) == 1
s = s.replace(old2, 'wpMenu.scrolls >= 13 && wpMenu.genesis === true, `${wpMenu.scrolls} scrolls`);', 1)
p.write_text(s); print("cdp wp -> wpMenu (harness-only rename)")
EOF
node --check cdp_test3.mjs && echo CDP-SYNTAX-OK
bash /home/wbic16/hub-build24.sh
