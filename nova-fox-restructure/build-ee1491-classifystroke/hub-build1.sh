#!/bin/bash
set -eu
cd ~/nf-repo
test ! -e builds/demo95
cp -a builds/demo94 builds/demo95
cd builds/demo95
python3 /tmp/patch-game3.py game3.js
python3 /tmp/patch-cdp.py cdp_test3.mjs
python3 - <<'PYEOF'
import pathlib
p = pathlib.Path("test3.mjs")
src = p.read_text()
block = pathlib.Path("/tmp/test-block.mjs.txt").read_text()
anchor = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert src.count(anchor) == 1, src.count(anchor)
p.write_text(src.replace(anchor, block + "\n" + anchor))
print("test3.mjs patched")
PYEOF
node --check game3.js && echo "CHECK game3.js OK"
node --check test3.mjs && echo "CHECK test3.mjs OK"
node --check cdp_test3.mjs && echo "CHECK cdp_test3.mjs OK"
grep -n "firstDir" game3.js | head
grep -c "classifyStroke seam:" test3.mjs
grep -n "STARTING ON A VERTEX" cdp_test3.mjs
