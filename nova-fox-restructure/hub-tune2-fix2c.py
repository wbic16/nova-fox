#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
with open(D+"test3.mjs", encoding="utf-8") as f: t = f.read()
def rep(s, old, new, n):
    c = s.count(old)
    assert c == 1, f"{n}: found {c}"
    return s.replace(old, new)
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
t = rep(t, "      fire(m, 1, 25, 30) === 0);",
  "      (fire(m, 1, 25, 30) ?? 0) === 0);", "spit-behind")
with open(D+"test3.mjs", "w", encoding="utf-8") as f: f.write(t)
print("fix2c OK")
