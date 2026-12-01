#!/usr/bin/env python3
import re
D = "/home/wbic16/nf-tune2/builds/demo73/"
with open(D+"test3.mjs", encoding="utf-8") as f: t = f.read()
def sub(pat, new, n):
    global t
    t2, c = re.subn(pat, lambda _: new, t, count=1)
    assert c == 1, f"{n}: subs={c}"
    t = t2

sub(r'const m2 = s\.spawnMonster\("nova", 11, 10, "surface"\); // no contact of its own',
    'const m2 = s.spawnMonster("nova", 14, 10, "surface"); // no contact of its own \u2014 25 cells from the fox (outside the sphere, so it never engages and the F-GAME-42 break never touches it), 4 behind the hunter\u2019s post-step cell (inside the pack radius)', "p3-m2")
sub(r'const \{ s, m \} = engageAt2\(\);\n(\s*)s\.strikeMonster\(m\); // the grudge burns \(aggro, AGGRO_TICKS unchanged\)',
    'const s = new Subspace();\n' + r'\1' + 's.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 2, 0);\n' + r'\1' + 's.monsters.length = 0;\n' + r'\1' + 'const m = s.spawnMonster("nova", 12, 8, "surface"); // row 8: a clean flee lane \u2014 row 12\u2019s ground stalls the chase against a rise (measured: the count starves and only the hard break fires)\n' + r'\1' + 's.tick({ realmId: "nova", bx: 25, bz: 17 }); // the fox at cell (12, 8): engagement\n' + r'\1' + 's.strikeMonster(m); // the grudge burns (aggro, AGGRO_TICKS unchanged)', "fg42-stage")
sub(r'const flee = \(\) => \{ fx \+= 2; return \{ realmId: "nova", bx: fx \* 2 \+ 1, bz: 25 \}; \};',
    'const flee = () => { fx += 2; return { realmId: "nova", bx: fx * 2 + 1, bz: 17 }; };', "fg42-flee-bz")
sub(r'Math\.hypot\(m\.gx - 12, m\.gy - 12\) <= 1, `at=\$\{m\.gx\},\$\{m\.gy\}`\);',
    'Math.hypot(m.gx - 12, m.gy - 8) <= 1, `at=${m.gx},${m.gy}`);', "fg42-home")
with open(D+"test3.mjs", "w", encoding="utf-8") as f: f.write(t)
print("fix4 OK")
