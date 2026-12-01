#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
def rep(s, old, new, n, cnt=1):
    c = s.count(old)
    assert c == cnt, f"{n}: expected {cnt}, found {c} for: {old[:90]!r}"
    return s.replace(old, new)

t = load("test3.mjs")
t = rep(t, "  SEARCH_TICKS, PACK_SHARE_CELLS, RISE_MIN_CELLS, REALM_SURFACE_CAP,",
"""  SEARCH_TICKS, PACK_SHARE_CELLS, RISE_MIN_CELLS, REALM_SURFACE_CAP,
  DISENGAGE_TICKS, DISENGAGE_HARD_MULT, PURSUIT_CAP_CELLS,
  MONSTER_TURN_RAD_PER_TICK, MONSTER_STRIKE_ARC_RAD,
  angleWrap, turnHeadingToward, headingAimCell, facingErrorRad, monsterMeshYaw,""", "imports")
t = rep(t, '  const player = { realmId: "nova", bx: 10, bz: gy * 2 + 1 };',
  '  const player = { realmId: "nova", bx: 31, bz: gy * 2 + 1 }; // the fox at cell (15, gy): across the border, inside the engage radius (F-GAME-33: 24 cells)', "press-in")
t = rep(t, """  check("fox vision: its range is the world's haunt radius, one constant",
    FAMILIAR_RANGE_CELLS === 48);""",
"""  check("fox vision: its range is the world's haunt radius, one constant (F-GAME-33: 24)",
    FAMILIAR_RANGE_CELLS === 24);""", "vision-pin")
t = rep(t, """  // Intercept: an aggroed thing runs to where the fox is GOING \u2014
  // it overshoots the fox's current cell toward his next one.""",
"""  // No intercept (F-GAME-33, re-pinning EE 1034): an aggroed thing
  // runs to the fox's CURRENT cell \u2014 the overshoot is gone, with
  // the reason stated in world.js: a chase that can be dodged is
  // a fight, one that cuts off every line is a tax.""", "intercept-comment")
t = rep(t, """  check("a running fox is intercepted: the hunter overshoots his cell",
    mk(19) === 22, `gx=${mk(19)}`);""",
"""  check("F-GAME-33: a running fox is NOT intercepted \u2014 the hunter runs to his current cell, never his next (EE 1034's overshoot is gone)",
    mk(19) === 21, `gx=${mk(19)}`);""", "intercept-pin")
t = rep(t, """    check("P-3: a rise lands beyond the farthest sight (34\u201344 cells)",
      !!risen && (() => {
        const d = Math.hypot(risen.gx - 12, risen.gy - 12);
        return d >= RISE_MIN_CELLS - 1 && d <= 45;
      })(),""",
"""    check("P-3/F-GAME-33: a rise lands far out (56\u201366 cells \u2014 beyond even the old engage radius)",
      !!risen && (() => {
        const d = Math.hypot(risen.gx - 12, risen.gy - 12);
        return d >= RISE_MIN_CELLS - 1 && d <= RISE_MIN_CELLS + 11;
      })(),""", "rise-pin")
t = rep(t, """      const mm = s2.spawnMonster("nova", 200, 200, "surface");
      mm.engaged = true; // engaged things never sink (EE 995) \u2014 the realm stays full""",
"""      const mm = s2.spawnMonster("nova", 14 + (i % 8), 14 + Math.floor(i / 8), "surface");
      mm.engaged = true; // engaged things never sink (EE 995) \u2014 staged inside the engage radius, where the F-GAME-33 latch holds \u2014 the realm stays full""", "cap-staging")

fg33 = r'''
// --- F-GAME-33 (EE 1328, ported EE 1364): monsters too aggressive -----------
// Will's demo72 verdict: the fight was never the complaint; the world
// would not leave the fox alone. Pins: engagement ends, pursuit is
// capped and dodgeable, rises arrive from far out. (Ported by hand
// from tune-aggression a4cda5f onto the EE 1361 head.)
{
  console.log("\n== F-GAME-33: disengage, pursuit cap, no intercept, far rises ==");
  check("F-GAME-33: the tuning constants stand as designed (disengage 120 ticks / 1.5x, pursuit cap 2, rise min 56)",
    DISENGAGE_TICKS === 120 && DISENGAGE_HARD_MULT === 1.5 &&
    PURSUIT_CAP_CELLS === 2 && RISE_MIN_CELLS === 56);

  const engageAt = () => {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 2, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 12, 12, "surface");
    s.tick({ realmId: "nova", bx: 25, bz: 25 }); // the fox at cell (12, 12)
    return { s, m };
  };

  {
    const { s, m } = engageAt();
    check("F-GAME-33: the staged thing engaged", m.engaged === true && (m.fightTicks || 0) >= 1);
    const far = { realmId: "nova", bx: 85, bz: 25 }; // the fox at cell (42, 12): 30 cells out
    for (let i = 0; i < DISENGAGE_TICKS - 1; i++) s.tick(far);
    check("F-GAME-33: 119 ticks beyond the radius \u2014 still engaged",
      m.engaged === true, `beyond=${m.beyondTicks}`);
    s.tick(far);
    check("F-GAME-33: the 120th tick beyond the radius \u2014 disengaged, clock and memory reset",
      m.engaged === false && m.fightTicks === 0 && m.fightStage === 0 &&
      m.mode === null && m.lastKnown === null &&
      s.wal.some((w) => w.op === "disengage"));
  }

  {
    const { s, m } = engageAt();
    const far = { realmId: "nova", bx: 85, bz: 25 };
    for (let i = 0; i < 60; i++) s.tick(far);
    s.tick({ realmId: "nova", bx: 25, bz: 25 }); // back inside the radius
    for (let i = 0; i < DISENGAGE_TICKS - 1; i++) s.tick(far);
    check("F-GAME-33: an interrupted count restarts \u2014 119 fresh ticks beyond, still engaged",
      m.engaged === true, `beyond=${m.beyondTicks}`);
    s.tick(far);
    check("F-GAME-33: the restarted count still clears at its own 120th tick",
      m.engaged === false);
  }

  {
    const { s, m } = engageAt();
    s.tick({ realmId: "nova", bx: 101, bz: 25 }); // the fox at cell (50, 12): 38 cells out
    check("F-GAME-33: beyond 1.5x the radius the latch clears immediately",
      m.engaged === false);
  }

  {
    const { s, m } = engageAt();
    s.strikeMonster(m);
    const far = { realmId: "nova", bx: 101, bz: 25 };
    for (let i = 0; i < 5; i++) s.tick(far);
    check("F-GAME-33: a live strike-grudge holds engagement beyond the hard bound (aggro is exempt)",
      m.engaged === true && m.aggro === true);
  }

  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0);
    s.monsters.length = 0;
    s.genesisLife = 1; // the living world is far past double genesis
    check("F-GAME-33: the staged world runs at monster speed 2", s.monsterSpeed() === 2);
    const m = s.spawnMonster("nova", 10, 10, "surface");
    m.role = "stalker"; m.aggro = true; m.aggroTicks = 9999;
    m.engaged = true; m.fightStage = 2; m.fightTicks = 999;
    s.tick({ realmId: "nova", bx: 61, bz: 21 }); // the fox at cell (30, 10), 20 cells east
    check("F-GAME-33: worst-case stacked pursuit still moves exactly the cap (2 cells/tick)",
      m.gx === 12 && m.gy === 10, `at=${m.gx},${m.gy}`);
  }
}

'''
tail = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert t.count(tail) == 1, f"tail count {t.count(tail)}"
t = t.replace(tail, fg33 + "\n" + tail)
save("test3.mjs", t)
print("test3 part1 OK")
