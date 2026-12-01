import pathlib, re, sys

D = pathlib.Path("/home/wbic16/nf-ee1427/builds/demo88")
w = D / "world.js"; t = D / "test3.mjs"
ws = w.read_text(); ts = t.read_text()

def sub(name, s, old, new, count=1):
    assert s.count(old) == count, f"{name}: found {s.count(old)} of expected {count}"
    return s.replace(old, new)

# --- world.js 1: guardianPhase thresholds at the thirds of 30 ---
ws = sub("phase-code", ws,
         "return m.hp <= 2 ? 3 : m.hp <= 4 ? 2 : 1;",
         "return m.hp <= 10 ? 3 : m.hp <= 20 ? 2 : 1;")
lines = ws.split("\n")
for i, ln in enumerate(lines):
    if "the Shadow's phase, from its wounds alone" in ln:
        assert "phase 2 at hp" in lines[i+1] and "phase 3 at hp" in lines[i+2], lines[i+1:i+3]
        lines[i]   = "// EE 1037 (item 3): the Shadow's phase, from its wounds alone \u2014"
        lines[i+1] = "// phase 1 unwounded-ish (hp 21\u201330), phase 2 at hp <= 20 (it learns"
        lines[i+2] = "// the rush), phase 3 at hp <= 10 (shorter tells, shorter mercy)."
        lines.insert(i+3, "// F-GAME-61: the thresholds are the thirds of its depth (hp 30).")
        break
else:
    sys.exit("phase comment not found")
ws = "\n".join(lines)

# --- world.js 2: spawn hp + its comment ---
ws = sub("spawn-hp", ws, 'kind === "guardian" ? 6 :', 'kind === "guardian" ? 30 :')
lines = ws.split("\n")
for i, ln in enumerate(lines):
    if "the Shadow takes SIX true strikes now" in ln:
        assert "but see the gate below" in lines[i+1] and "shuttered Heart is" in lines[i+2], lines[i+1:i+3]
        lines[i:i+3] = [
            "      // EE 1037 (item 3): the Shadow takes SIX true strikes now \u2014",
            "      // but see the gate below: most strikes are not true. The",
            "      // number is not the difficulty; the shuttered Heart is.",
            "      // F-GAME-61 (EE 1443): Will's played verdict \u2014 \"fight was",
            "      // far too easy\" \u2014 the cadence alone did not bite, so the",
            "      // Heart is deepened behind the same gate: hp 30, ten",
            "      // charged Lance strikes on the exposed Heart, phases",
            "      // still at the thirds (20/10). The gate still teaches.",
        ]
        break
else:
    sys.exit("spawn comment not found")
ws = "\n".join(lines)
w.write_text(ws)

# --- test3.mjs re-pin 1: raw strike count ---
ts = sub("repin-raw", ts,
"""  // EE 1037 (item 3): the Shadow's heart is deep — six strikes of
  // raw subspace damage (the view's gate is a separate pin, below).
  check("guardian holds through five strikes",
    s.strikeMonster(g) === false && s.strikeMonster(g) === false &&
    s.strikeMonster(g) === false && s.strikeMonster(g) === false &&
    s.strikeMonster(g) === false && g.alive);
  check("guardian falls to the sixth", s.strikeMonster(g) === true && !g.alive);""",
"""  // EE 1037 (item 3): the Shadow's heart is deep — strikes of raw
  // subspace damage (the view's gate is a separate pin, below).
  // F-GAME-61 re-pin: the heart was deepened (hp 6 -> 30), so the
  // raw count moves with it — twenty-nine holds, the thirtieth fells.
  check("guardian holds through twenty-nine strikes",
    (() => { for (let i = 0; i < 29; i++) if (s.strikeMonster(g)) return false;
             return g.alive && g.hp === 1; })());
  check("guardian falls to the thirtieth", s.strikeMonster(g) === true && !g.alive);""")

# --- test3.mjs re-pin 2: wake hp + phase thirds ---
ts = sub("repin-wake", ts,
"""  check("the Shadow wakes with 6 hp and a shuttered heart (gate 0)",
    g.hp === 6 && guardianStrikeDamage(g, { damage: 1, charged: false }) === 0);""",
"""  check("the Shadow wakes with 30 hp and a shuttered heart (gate 0) (F-GAME-61 re-pin: hp 6 -> 30)",
    g.hp === 30 && guardianStrikeDamage(g, { damage: 1, charged: false }) === 0);""")
ts = sub("repin-phases", ts,
"""  check("phases follow the heart's depth (6/4/2)",
    guardianPhase(g) === 1 && (g.hp = 4, guardianPhase(g) === 2) &&
    (g.hp = 2, guardianPhase(g) === 3) && (g.hp = 6, guardianPhase(g) === 1));""",
"""  check("phases follow the heart's depth — the thirds of 30 (30/20/10) (F-GAME-61 re-pin)",
    guardianPhase(g) === 1 && (g.hp = 21, guardianPhase(g) === 1) &&
    (g.hp = 20, guardianPhase(g) === 2) && (g.hp = 11, guardianPhase(g) === 2) &&
    (g.hp = 10, guardianPhase(g) === 3) && (g.hp = 30, guardianPhase(g) === 1));""")

# --- test3.mjs re-pin 3: P-3 stats ---
ts = sub("repin-p3-name", ts,
'check("P-3: stats stand as shipped (surface 3 per F-GROK-9, wisp 2, guardian 6)"',
'check("P-3: stats stand as shipped (surface 3 per F-GROK-9, wisp 2, guardian 30 per F-GAME-61)"')
ts = sub("repin-p3-val", ts,
's.spawnMonster("nova", 27, 19, "guardian").hp === 6;',
's.spawnMonster("nova", 27, 19, "guardian").hp === 30;')
t.write_text(ts)
print("all edits applied")
