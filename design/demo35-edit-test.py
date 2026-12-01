#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/test3.mjs"
t = p.read_text(encoding="utf-8")

def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f"count {t.count(old)} != {n} for: {old[:80]!r}"
    t = t.replace(old, new)

# --- imports -----------------------------------------------------------------
sub(
"""  AGGRO_TICKS, TRAVERSAL_GROWTH_FLOOR, TRAVERSAL_CELLS,""",
"""  AGGRO_TICKS, TRAVERSAL_GROWTH_FLOOR, TRAVERSAL_CELLS,
  guardianPhase, guardianStrikeDamage,""")

# --- the guardian's hp pin follows the ruled difficulty (3 -> 6) -------------
sub(
"""  const g = s.spawnMonster("nova", 27, 19, "guardian");
  check("guardian holds through two strikes",
    s.strikeMonster(g) === false && s.strikeMonster(g) === false && g.alive);
  check("guardian falls to the third", s.strikeMonster(g) === true && !g.alive);""",
"""  const g = s.spawnMonster("nova", 27, 19, "guardian");
  // EE 1037 (item 3): the Shadow's heart is deep — six strikes of
  // raw subspace damage (the view's gate is a separate pin, below).
  check("guardian holds through five strikes",
    s.strikeMonster(g) === false && s.strikeMonster(g) === false &&
    s.strikeMonster(g) === false && s.strikeMonster(g) === false &&
    s.strikeMonster(g) === false && g.alive);
  check("guardian falls to the sixth", s.strikeMonster(g) === true && !g.alive);""")

# --- EE 1037: the Shadow's fight — gate, phases, the state machine ------------
sub(
"""// --- the quest: reaching the deep stone grants the hat -------------------""",
"""// --- EE 1037 (item 3): the Shadow's gate and phases -------------------------
{
  const s = new Subspace();
  s.getScroll("nova", 0, 0);
  s.monsters.length = 0;
  const g = s.spawnMonster("nova", 27, 19, "guardian");
  check("the Shadow wakes with 6 hp and a shuttered heart (gate 0)",
    g.hp === 6 && guardianStrikeDamage(g, { damage: 1, charged: false }) === 0);
  check("a charged blow cracks the shutter for exactly 1",
    guardianStrikeDamage(g, { damage: 2, charged: true }) === 1);
  check("phases follow the heart's depth (6/4/2)",
    guardianPhase(g) === 1 && (g.hp = 4, guardianPhase(g) === 2) &&
    (g.hp = 2, guardianPhase(g) === 3) && (g.hp = 6, guardianPhase(g) === 1));
  g.boss = { state: "exposed", ticksLeft: 3, slamTick: 0, slamCell: null,
             rushDir: null, afterRush: false, engaged: true };
  check("in the exposure the gate pays the damage, +1 charged",
    guardianStrikeDamage(g, { damage: 1, charged: false }) === 1 &&
    guardianStrikeDamage(g, { damage: 1, charged: true }) === 2 &&
    guardianStrikeDamage(g, { damage: 2, charged: false }) === 2);
  const m = s.spawnMonster("nova", 10, 10, "surface");
  check("the gate is the guardian's alone (others take the damage)",
    guardianStrikeDamage(m, { damage: 2, charged: false }) === 2 &&
    guardianPhase(m) === 0);
}

// --- EE 1037 (item 3): the Shadow's state machine, ticked -------------------
{
  const s = new Subspace();
  s.getScroll("nova", 0, 0);
  s.monsters.length = 0;
  const g = s.spawnMonster("nova", 27, 19, "guardian");
  const far = { realmId: "nova", bx: 10, bz: 10 }; // cell (5,5): far off
  s.tick(far); s.tick(far);
  check("unwoken, the Shadow keeps its post",
    g.boss && g.boss.state === "guard" && g.gx === 27 && g.gy === 19,
    `state=${g.boss && g.boss.state} at ${g.gx},${g.gy}`);
  // The fox steps to the next cell: the fight must come — stalk,
  // the telegraph, the fall, the exposure — in that order.
  const near = { realmId: "nova", bx: 26 * 2 + 1, bz: 19 * 2 + 1 };
  const seen = [];
  for (let i = 0; i < 10 && !(g.boss && g.boss.slamTick > 0); i++) {
    s.tick(near);
    if (g.boss) seen.push(g.boss.state);
  }
  check("the Shadow wakes and stalks when the fox closes",
    seen.includes("stalk") || seen.includes("telegraph"), `seen=${seen.join(",")}`);
  check("the telegraph precedes the fall (never a slam from nowhere)",
    seen.includes("telegraph") && g.boss.slamTick > 0, `seen=${seen.join(",")}`);
  for (let i = 0; i < 3 && g.boss.state !== "exposed"; i++) s.tick(near);
  check("the fall leaves the Heart exposed",
    g.boss.state === "exposed", `state=${g.boss.state}`);
  check("the slam read the fox's cell as its mark",
    g.boss.slamCell && Math.abs(g.boss.slamCell.gx - 26) <= 1 &&
    Math.abs(g.boss.slamCell.gy - 19) <= 1,
    `slamCell=${JSON.stringify(g.boss.slamCell)}`);
}

// --- the quest: reaching the deep stone grants the hat -------------------""")

# --- source pins in the tail block ----------------------------------------------
sub(
"""  check("flight is a remappable binding, default H",
    game.includes('{ id: "fly", label: "Fly", def: "KeyH" }'));""",
"""  check("flight is a remappable binding, default H",
    game.includes('{ id: "fly", label: "Fly", def: "KeyH" }'));
  check("EE 1037: the dash is a remappable binding, default J",
    game.includes('{ id: "dash", label: "Dash", def: "KeyJ" }'));
  check("EE 1037: the Heart is drawn once, braided, from Will's material",
    game.includes("function heartCanvas()") && game.includes("#a14a56") &&
    game.includes("#f9dd74") && game.includes("heartArtProfile"));
  check("EE 1037: the strike answers to the Heart's gate",
    game.includes("guardianStrikeDamage(best, { damage, charged })"));
  check("EE 1037: the skills stand on the HUD and in the guide",
    page.includes('id="skills"') && game.includes("function updateSkillsLine") &&
    game.includes("The Ward, turned outward"));
  check("EE 1037: the Shadow's slam lands in the view",
    game.includes("function stepGuardianSlam") && game.includes("slam()"));""")

p.write_text(t, encoding="utf-8")
print("test3 pins applied")
