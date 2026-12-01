#!/usr/bin/env python3
import re
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
def rep(s, old, new, n, cnt=1):
    c = s.count(old)
    assert c == cnt, f"{n}: expected {cnt}, found {c} for: {old[:80]!r}"
    return s.replace(old, new)

w = load("world.js")
assert "return Math.floor(b / 2)" in w or "Math.floor(b / 2)" in w, "cellOfBlock body unexpected"
g = load("game3.js")
g = rep(g, "  sub.armLoginGuard(cellOfBlock(a.x), cellOfBlock(a.z)); // F-GAME-43: the guard re-raises at respawn too",
  "  sub.armLoginGuard(Math.floor(a.x / 2), Math.floor(a.z / 2)); // F-GAME-43: the guard re-raises at respawn too (cellOfBlock inlined: the suite's respawn extraction harness does not carry the name)", "respawn-cell")
save("game3.js", g)
print("game3 respawn cell OK")

t = load("test3.mjs")
# FG43 source pin follows the inlined form
t = rep(t, 'game.includes("sub.armLoginGuard(cellOfBlock(a.x), cellOfBlock(a.z))"));',
  'game.includes("sub.armLoginGuard(Math.floor(a.x / 2), Math.floor(a.z / 2))"));', "fg43-srcpin")

# --- EE 1023 re-stage: aggro hunts from beyond the haunt, inside the break geometry ---
t = rep(t, """  const m = s.spawnMonster("nova", 70, 12, "surface");
  m.hp = 3; // a tough hide, so the thing lives to hold a grudge""",
"""  const m = s.spawnMonster("nova", 42, 12, "surface"); // EE 1368 re-stage: 30 cells from the fox \u2014 beyond the haunt, inside the 36-cell hard break (at EE 1023's 58 cells the F-GAME-42 break now fires on the first tick, by design)
  m.hp = 3; // a tough hide, so the thing lives to hold a grudge""", "ee1023-stage")
t = rep(t, 'check("EE 1023: an aggroed thing hunts from beyond its haunt", m.gx < gx0, `gx ${gx0} -> ${m.gx}`);',
  'check("EE 1023: an aggroed thing hunts from beyond its haunt (inside the F-GAME-42 break geometry)", m.gx < gx0, `gx ${gx0} -> ${m.gx}`);', "ee1023-label")

# --- intercept pins re-pinned to F-GAME-44 separation ---
t = rep(t, """  check("F-GAME-33: a running fox is NOT intercepted \\u2014 the hunter runs to his current cell, never his next (EE 1034's overshoot is gone)",
    mk(19) === 21, `gx=${mk(19)}`);""",
"""  check("F-GAME-33/44: a running fox is NOT intercepted \\u2014 the hunter closes to the cell beside his current cell, never his next (EE 1034's overshoot is gone; F-GAME-44: it may not land ON his cell)",
    mk(19) === 20, `gx=${mk(19)}`);""", "intercept-repin")
t = rep(t, """  check("a standing fox is simply reached",
    mk(21) === 21, `gx=${mk(21)}`);""",
"""  check("a standing fox is reached to closest approach \u2014 the adjacent cell, held (F-GAME-44 separation)",
    mk(21) === 20, `gx=${mk(21)}`);""", "standing-repin")

# --- P-3 pack block re-stage inside the break geometry ---
t = rep(t, """    // The share is only observable beyond the sphere (inside it,
    // every packmate has its own contact), so the hunter's contact
    // is a grudge: an aggroed thing hunts from ANY range (EE 1023).
    // The fox is 80 cells west; the packmate stands 7 cells behind
    // the hunter's post-step position \u2014 inside the pack radius,
    // outside the strike-aggro radius that would wake it directly.
    const m2 = s.spawnMonster("nova", 11, 10, "surface"); // no contact of its own
    const m1 = s.spawnMonster("nova", 19, 10, "surface"); // aggroed: contact at any range
    m1.role = "hunter"; m2.role = "hunter";
    m1.aggro = true; m1.aggroTicks = 9999;
    s.tick({ realmId: "nova", bx: -121, bz: 21 }); // the fox at cell (-61, 10)
    check("P-3: contact writes the hunter's last known place",
      m1.mode === "hunt" && m1.lastKnown && m1.lastKnown.x === -61 && m1.lastKnown.y === 10,
      `mode=${m1.mode} lk=${JSON.stringify(m1.lastKnown)}`);
    check("P-3: the pack is told \\u2014 a packmate beyond the sphere shares the place",
      m2.mode === "hunt" && m2.lastKnown && m2.lastKnown.x === -61,
      `mode=${m2.mode} lk=${JSON.stringify(m2.lastKnown)}`);""",
"""    // The share is only observable beyond the sphere (inside it,
    // every packmate has its own contact), so the hunter's contact
    // is a grudge: an aggroed thing hunts from ANY range (EE 1023).
    // EE 1368 re-stage: the fox is 30 cells west \u2014 beyond the
    // sphere, inside the 36-cell hard break (at the original 80
    // cells the F-GAME-42 range break now clears the contact on
    // the first tick, by design: running away makes the fox safe).
    // The packmate stands 7 cells behind the hunter's post-step
    // position \u2014 inside the pack radius, outside the
    // strike-aggro radius that would wake it directly.
    const m2 = s.spawnMonster("nova", 11, 10, "surface"); // no contact of its own
    const m1 = s.spawnMonster("nova", 19, 10, "surface"); // aggroed: contact at any range
    m1.role = "hunter"; m2.role = "hunter";
    m1.aggro = true; m1.aggroTicks = 9999;
    s.tick({ realmId: "nova", bx: -21, bz: 21 }); // the fox at cell (-11, 10)
    check("P-3: contact writes the hunter's last known place",
      m1.mode === "hunt" && m1.lastKnown && m1.lastKnown.x === -11 && m1.lastKnown.y === 10,
      `mode=${m1.mode} lk=${JSON.stringify(m1.lastKnown)}`);
    check("P-3: the pack is told \\u2014 a packmate beyond the sphere shares the place",
      m2.mode === "hunt" && m2.lastKnown && m2.lastKnown.x === -11,
      `mode=${m2.mode} lk=${JSON.stringify(m2.lastKnown)}`);""", "p3-restage")

# --- F-GAME-42 aggro scenario: the fox keeps fleeing (gap stays open) ---
t = rep(t, """  // Break timing: 9 ticks beyond the radius still engaged, the
  // 10th clears \\u2014 and it clears WHILE the grudge burns.
  {
    const { s, m } = engageAt2();
    s.strikeMonster(m); // the grudge burns (aggro, AGGRO_TICKS unchanged)
    for (let i = 0; i < 9; i++) s.tick(FAR30);
    check("F-GAME-42: 9 ticks beyond the radius under a burning grudge \\u2014 still engaged",
      m.engaged === true, `beyond=${m.beyondTicks}`);
    s.tick(FAR30);""",
"""  // Break timing: 9 ticks beyond the radius still engaged, the
  // 10th clears \\u2014 and it clears WHILE the grudge burns. The fox
  // RUNS (2 cells/tick against the hunter's capped 1-2): a fox who
  // merely stood 30 cells out would be re-closed inside the radius
  // by the hunting thing and the count would rightly restart \u2014
  // the fixture's fox is fleeing, so the staging flees.
  {
    const { s, m } = engageAt2();
    s.strikeMonster(m); // the grudge burns (aggro, AGGRO_TICKS unchanged)
    let fx = 42; // the fox's cell, fleeing east from 30 cells out
    const flee = () => { fx += 2; return { realmId: "nova", bx: fx * 2 + 1, bz: 25 }; };
    for (let i = 0; i < 9; i++) s.tick(flee());
    check("F-GAME-42: 9 ticks beyond the radius under a burning grudge \\u2014 still engaged",
      m.engaged === true, `beyond=${m.beyondTicks}`);
    s.tick(flee());""", "fg42-flee")
t = rep(t, """    // Safety holds: 25 more ticks out there \\u2014 no pursuit, no strikes.
    s.fightEvents.length = 0;
    for (let i = 0; i < 25; i++) s.tick(FAR30);""",
"""    // Safety holds: 25 more ticks out there \\u2014 no pursuit, no strikes.
    s.fightEvents.length = 0;
    for (let i = 0; i < 25; i++) s.tick(flee());""", "fg42-flee2")
save("test3.mjs", t)
print("test3 fix3 OK")
