#!/usr/bin/env python3
import re
D = "/home/wbic16/nf-tune2/builds/demo73/"
with open(D+"test3.mjs", encoding="utf-8") as f: t = f.read()
def sub(pat, new, n, flags=0):
    global t
    t2, c = re.subn(pat, lambda _: new, t, count=1, flags=flags)
    assert c == 1, f"{n}: subs={c}"
    t = t2

# fg43 source pin (respawn inlined form)
sub(r'game\.includes\("sub\.armLoginGuard\(cellOfBlock\(a\.x\), cellOfBlock\(a\.z\)\)"\)\);',
    'game.includes("sub.armLoginGuard(Math.floor(a.x / 2), Math.floor(a.z / 2))"));', "fg43-srcpin")
# EE 1023 re-stage
sub(r'const m = s\.spawnMonster\("nova", 70, 12, "surface"\);',
    'const m = s.spawnMonster("nova", 42, 12, "surface"); // EE 1368 re-stage: 30 cells from the fox \u2014 beyond the haunt, inside the 36-cell hard break (at EE 1023\u2019s 58 cells the F-GAME-42 break now fires on the first tick, by design)', "ee1023-stage")
sub(r'check\("EE 1023: an aggroed thing hunts from beyond its haunt"',
    'check("EE 1023: an aggroed thing hunts from beyond its haunt (inside the F-GAME-42 break geometry)"', "ee1023-label")
# intercept pins -> separation behaviour
sub(r'check\("F-GAME-33: a running fox is NOT intercepted[^\n]*\n\s*mk\(19\) === 21, `gx=\$\{mk\(19\)}`\);',
    'check("F-GAME-33/44: a running fox is NOT intercepted \u2014 the hunter closes to the cell beside his current cell, never his next (EE 1034\u2019s overshoot is gone; F-GAME-44: it may not land ON his cell)",\n    mk(19) === 20, `gx=${mk(19)}`);', "intercept-repin")
sub(r'check\("a standing fox is simply reached",\s*\n\s*mk\(21\) === 21, `gx=\$\{mk\(21\)}`\);',
    'check("a standing fox is reached to closest approach \u2014 the adjacent cell, held (F-GAME-44 separation)",\n    mk(21) === 20, `gx=${mk(21)}`);', "standing-repin")
# P-3 pack re-stage: coordinates only + one comment line
sub(r's\.tick\(\{ realmId: "nova", bx: -121, bz: 21 \}\); // the fox at cell \(-61, 10\)',
    's.tick({ realmId: "nova", bx: -21, bz: 21 }); // the fox at cell (-11, 10) \u2014 EE 1368 re-stage: 30 cells out, beyond the sphere, inside the 36-cell hard break (at the original 80 cells the F-GAME-42 range break clears the contact on the first tick, by design)', "p3-fox")
sub(r'm1\.lastKnown\.x === -61', 'm1.lastKnown.x === -11', "p3-lk1")
sub(r'm2\.lastKnown\.x === -61', 'm2.lastKnown.x === -11', "p3-lk2")
# F-GAME-42 aggro scenario: fleeing fox
sub(r'for \(let i = 0; i < 9; i\+\+\) s\.tick\(FAR30\);\n(\s*)check\("F-GAME-42: 9 ticks beyond the radius under a burning grudge',
    'let fx = 42; // the fox\u2019s cell, fleeing east from 30 cells out (a fox who merely stood would be re-closed inside the radius by the hunting thing and the count would rightly restart \u2014 the fixture\u2019s fox is fleeing, so the staging flees)\n' + r'\1' + 'const flee = () => { fx += 2; return { realmId: "nova", bx: fx * 2 + 1, bz: 25 }; };' + '\n' + r'\1' + 'for (let i = 0; i < 9; i++) s.tick(flee());\n' + r'\1' + 'check("F-GAME-42: 9 ticks beyond the radius under a burning grudge', "fg42-flee")
sub(r's\.tick\(FAR30\);\n(\s*)check\("F-GAME-42: the 10th tick beyond the radius breaks',
    's.tick(flee());\n' + r'\1' + 'check("F-GAME-42: the 10th tick beyond the radius breaks', "fg42-flee-tick")
sub(r'for \(let i = 0; i < 25; i\+\+\) s\.tick\(FAR30\);',
    'for (let i = 0; i < 25; i++) s.tick(flee());', "fg42-flee2")
with open(D+"test3.mjs", "w", encoding="utf-8") as f: f.write(t)
print("fix3b OK")
