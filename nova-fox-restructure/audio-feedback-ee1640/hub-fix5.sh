#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
sed -n '6430,6440p' game3.js
python3 - << 'PYEOF'
p = "game3.js"
src = open(p, encoding="utf-8").read()
def rep(old, new, label):
    global src
    assert src.count(old) == 1, f"{label}: {src.count(old)}x"
    src = src.replace(old, new)
rep("let afxHopSeq = 0, afxStepSeq = 0, afxSwingSeq = 0, afxHitSeq = 0;",
    "let afxHopSeq = 0, afxLandSeq = 0, afxStepSeq = 0, afxSwingSeq = 0, afxHitSeq = 0;",
    "afxLandSeq declared")
old_land = 'const pr = hopLandProfile({ impact: Math.abs(prevVy), surface: surf, dance: performance.now() < afxDanceUntil, seq: afxDanceBeats });'
new_land = 'const inDance = performance.now() < afxDanceUntil;\n      const pr = hopLandProfile({ impact: Math.abs(prevVy), surface: surf, dance: inDance, seq: inDance ? afxDanceBeats : ++afxLandSeq });'
rep(old_land, new_land, "landing sequences by its own counter")
open(p, "w", encoding="utf-8").write(src)
print("landing seq fix applied")
PYEOF
python3 - << 'PYEOF'
p = "test3.mjs"
src = open(p, encoding="utf-8").read()
old = 'check("afx wiring: the impact-9 landing gate is gone; landings play the profile (F-GAME-106)",'
assert src.count(old) == 1
add = '''  check("afx wiring: landings sequence by their own counter, not the dance beat count (F-GAME-106)",
    game.includes("seq: inDance ? afxDanceBeats : ++afxLandSeq") && game.includes("let afxHopSeq = 0, afxLandSeq = 0"));
'''
src = src.replace(old, add + old)
open(p, "w", encoding="utf-8").write(src)
print("pin added")
PYEOF
python3 build3.py --lite > /tmp/build146.log 2>&1
echo "build exit: $?"
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -2 /tmp/unit146.log
grep '^FAIL' /tmp/unit146.log | head -5
