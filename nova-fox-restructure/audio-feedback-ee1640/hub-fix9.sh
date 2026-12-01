#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 - << 'PYEOF'
p = "test3.mjs"
lines = open(p, encoding="utf-8").read().split("\n")
mine = [i for i, l in enumerate(lines) if "landings sequence by their own counter" in l]
assert len(mine) == 1, mine
i = mine[0]
del lines[i:i + 2]
gi = next(i for i, l in enumerate(lines) if 'const gsrc = readFileSync' in l)
add = [
  '    check("afx wiring: landings sequence by their own counter, not the dance beat count (F-GAME-106)",',
  '      gsrc.includes("seq: inDance ? afxDanceBeats : ++afxLandSeq") && gsrc.includes("let afxHopSeq = 0, afxLandSeq = 0"));',
]
lines[gi + 1:gi + 1] = add
open(p, "w", encoding="utf-8").write("\n".join(lines))
print("pin relocated under gsrc")
PYEOF
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -2 /tmp/unit146.log
grep 'landings sequence' /tmp/unit146.log
