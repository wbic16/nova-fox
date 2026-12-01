#!/usr/bin/env python3
# demo34 (EE 1034 batch): update the four pins that assumed surface hp 1.
# Item 3 deliberately makes surface things hp 2; the pins now strike twice
# and keep every original assertion (scar, score, reap, carry-the-dead).
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/test3.mjs"
    s = open(p).read()
    s = rep(s,
      'check("one strike edits a surface thing out", s.strikeMonster(m) === true && !m.alive);',
      'check("EE 1034: a surface thing holds through one strike (hp 2)",\n'
      '    s.strikeMonster(m) === false && m.alive);\n'
      '  check("the second strike edits a surface thing out", s.strikeMonster(m) === true && !m.alive);')
    s = rep(s,
      '  const m = s.spawnMonster("nova", 12, 12, "surface");\n  s.strikeMonster(m);\n  check("a scar scores 50 (90 total)", totalScore(s) === 90);',
      '  const m = s.spawnMonster("nova", 12, 12, "surface");\n  s.strikeMonster(m); s.strikeMonster(m); // EE 1034: surface hp 2\n  check("a scar scores 50 (90 total)", totalScore(s) === 90);')
    s = rep(s,
      '  const m3 = s3.spawnMonster("nova", 12, 12, "surface");\n  s3.strikeMonster(m3);',
      '  const m3 = s3.spawnMonster("nova", 12, 12, "surface");\n  s3.strikeMonster(m3); s3.strikeMonster(m3); // EE 1034: surface hp 2')
    s = rep(s,
      '  const d = s.spawnMonster("nova", 14, 14, "surface");\n  s.strikeMonster(d);\n  check("the dead cannot be carried",',
      '  const d = s.spawnMonster("nova", 14, 14, "surface");\n  s.strikeMonster(d); s.strikeMonster(d); // EE 1034: surface hp 2\n  check("the dead cannot be carried",')
    open(p, "w").write(s)
    print("test3.mjs hp-2 pins updated in", d)
