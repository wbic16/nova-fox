#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 - << 'PYEOF'
p = "test3.mjs"
src = open(p, encoding="utf-8").read()
old = 'game.includes("sfx.step(); humNoteFoxAction();") && game.includes("sfx.jump(); humNoteFoxAction();")'
new = 'game.includes("sfx.step(sp);\\n      humNoteFoxAction();") && game.includes("sfx.jump(lp); humNoteFoxAction();")'
assert src.count(old) == 1, src.count(old)
src = src.replace(old, new)
open(p, "w", encoding="utf-8").write(src)
print("F-GAME-87 pin re-pinned to the profiled seams (hum timestamps unchanged)")
PYEOF
echo '--- build ---'
python3 build3.py 2>&1 | tail -15
echo '--- unit ---'
node test3.mjs 2>&1 | tail -8
