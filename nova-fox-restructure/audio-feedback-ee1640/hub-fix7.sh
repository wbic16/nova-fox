#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 - << 'PYEOF'
p = "test3.mjs"
lines = open(p, encoding="utf-8").read().split("\n")
idx = next(i for i, l in enumerate(lines) if "afx wiring: landings sound through the profile" in l)
add = [
  '    check("afx wiring: landings sequence by their own counter, not the dance beat count (F-GAME-106)",',
  '      game.includes("seq: inDance ? afxDanceBeats : ++afxLandSeq") && game.includes("let afxHopSeq = 0, afxLandSeq = 0"));',
]
lines[idx:idx] = add
open(p, "w", encoding="utf-8").write("\n".join(lines))
print("pin added at line", idx + 1)
PYEOF
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -2 /tmp/unit146.log
grep -c 'landings sequence by their own counter' /tmp/unit146.log
