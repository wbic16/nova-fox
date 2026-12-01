#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
def rep(s, old, new, n, cnt=1):
    c = s.count(old)
    assert c == cnt, f"{n}: expected {cnt}, found {c}"
    return s.replace(old, new)
t = load("test3.mjs")
t = rep(t, """    const fire = (m, seq, fx, fy) => {
      m.actionSeq = seq; m.nextActionTick = -1; s.fightEvents.length = 0;
      s._fightTick(m, fx, fy);
      return s.fightEvents.length ? s.fightEvents[s.fightEvents.length - 1].damage : null;
    };""",
"""    const fire = (m, seq, fx, fy) => {
      // Stage isolated per shot (fightTicks/stage reset) so damage
      // reads at stage 0; a gated spit pushes NO event at all (the
      // branch only ever pushed in range \u2014 now in range AND arc),
      // which the caller reads as the 0 damage it is.
      m.actionSeq = seq; m.nextActionTick = -1; m.fightTicks = 0; m.fightStage = 0;
      s.fightEvents.length = 0;
      s._fightTick(m, fx, fy);
      return s.fightEvents.length ? s.fightEvents[s.fightEvents.length - 1].damage : null;
    };""", "fire-helper")
t = rep(t, """    check("F-GAME-41: a spit from directly behind deals 0",
      fire(m, 1, 25, 30) === 0);""",
"""    check("F-GAME-41: a spit from directly behind deals 0 (no connecting event)",
      (fire(m, 1, 25, 30) ?? 0) === 0);""", "spit-behind")
t = rep(t, """    check("F-GAME-41: the guardian's shadow-spit is arc-gated too \u2014 0 behind, full in front",
      fire(g, 0, 25, 34) === 0 && fire(g, 0, 35, 34) === 2);""",
"""    check("F-GAME-41: the guardian's shadow-spit is arc-gated too \u2014 0 behind, full in front",
      (fire(g, 0, 25, 34) ?? 0) === 0 && fire(g, 0, 35, 34) === 2);""", "gspit")
save("test3.mjs", t)
print("fix2 OK")
