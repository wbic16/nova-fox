#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
grep -n 'afx wiring' test3.mjs | head -4
python3 - << 'PYEOF'
p = "test3.mjs"
src = open(p, encoding="utf-8").read()
import re
m = re.search(r'.*afx wiring: the impact-9 landing gate.*\n', src)
assert m, "anchor not found"
add = '''  check("afx wiring: landings sequence by their own counter, not the dance beat count (F-GAME-106)",
    game.includes("seq: inDance ? afxDanceBeats : ++afxLandSeq") && game.includes("let afxHopSeq = 0, afxLandSeq = 0"));
'''
src = src.replace(m.group(0), add + m.group(0))
open(p, "w", encoding="utf-8").write(src)
print("pin added")
PYEOF
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -2 /tmp/unit146.log
