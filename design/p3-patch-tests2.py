#!/usr/bin/env python3
# P-3 pin fix: the pack-share scenario must use AGGRO contact (any
# range) — inside the 48-cell sphere every packmate has its own
# contact, so the share is only observable beyond it.
import sys

path = sys.argv[1]
src = open(path, encoding="utf-8").read()

def rep(old, new):
    global src
    n = src.count(old)
    if n != 1:
        raise SystemExit(f"ANCHOR FAIL ({n}x): {old[:80]!r}")
    src = src.replace(old, new)

rep(
"""    const m2 = s.spawnMonster("nova", 11, 10, "surface"); // 49 cells out: no contact of its own
    const m1 = s.spawnMonster("nova", 19, 10, "surface"); // 41 cells out: contact
    m1.role = "hunter"; m2.role = "hunter";
    s.tick({ realmId: "nova", bx: 121, bz: 21 }); // the fox at cell (60, 10)
    check("P-3: contact writes the hunter's last known place",
      m1.mode === "hunt" && m1.lastKnown && m1.lastKnown.x === 60 && m1.lastKnown.y === 10,
      `mode=${m1.mode} lk=${JSON.stringify(m1.lastKnown)}`);
    check("P-3: the pack is told — a packmate beyond the sphere shares the place",
      m2.mode === "hunt" && m2.lastKnown && m2.lastKnown.x === 60,
      `mode=${m2.mode} lk=${JSON.stringify(m2.lastKnown)}`);
    const far = { realmId: "nova", bx: 401, bz: 21 }; // the fox at cell (200, 10): gone""",
"""    // The share is only observable beyond the sphere (inside it,
    // every packmate has its own contact), so the hunter's contact
    // is a grudge: an aggroed thing hunts from ANY range (EE 1023).
    // The fox is 80 cells west; the packmate stands 7 cells behind
    // the hunter's post-step position — inside the pack radius,
    // outside the strike-aggro radius that would wake it directly.
    const m2 = s.spawnMonster("nova", 11, 10, "surface"); // no contact of its own
    const m1 = s.spawnMonster("nova", 19, 10, "surface"); // aggroed: contact at any range
    m1.role = "hunter"; m2.role = "hunter";
    m1.aggro = true; m1.aggroTicks = 9999;
    s.tick({ realmId: "nova", bx: -121, bz: 21 }); // the fox at cell (-61, 10)
    check("P-3: contact writes the hunter's last known place",
      m1.mode === "hunt" && m1.lastKnown && m1.lastKnown.x === -61 && m1.lastKnown.y === 10,
      `mode=${m1.mode} lk=${JSON.stringify(m1.lastKnown)}`);
    check("P-3: the pack is told — a packmate beyond the sphere shares the place",
      m2.mode === "hunt" && m2.lastKnown && m2.lastKnown.x === -61,
      `mode=${m2.mode} lk=${JSON.stringify(m2.lastKnown)}`);
    m1.aggro = false; m1.aggroTicks = 0; // the grudge cools (EE 1023's own pin idiom)
    const far = { realmId: "nova", bx: 401, bz: 21 }; // the fox at cell (200, 10): gone""")

open(path, "w", encoding="utf-8").write(src)
print("pack pin fixed")
