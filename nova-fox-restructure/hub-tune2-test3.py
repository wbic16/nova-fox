#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
def rep(s, old, new, n, cnt=1):
    c = s.count(old)
    assert c == cnt, f"{n}: expected {cnt}, found {c} for: {old[:80]!r}"
    return s.replace(old, new)

t = load("test3.mjs")
t = rep(t, "  DISENGAGE_TICKS, DISENGAGE_HARD_MULT, PURSUIT_CAP_CELLS,",
  "  DISENGAGE_TICKS, DISENGAGE_HARD_MULT, PURSUIT_CAP_CELLS,\n  REENGAGE_TICKS, REENGAGE_CLOSE_CELLS, LOGIN_GUARD_TICKS,", "imports2")
t = rep(t, "    DISENGAGE_TICKS === 120 && DISENGAGE_HARD_MULT === 1.5 &&",
  "    DISENGAGE_TICKS === 10 && DISENGAGE_HARD_MULT === 1.5 &&", "const10")
t = rep(t, 'check("F-GAME-33: the tuning constants stand as designed (disengage 120 ticks / 1.5x, pursuit cap 2, rise min 56)"',
  'check("F-GAME-33/42: the tuning constants stand as designed (disengage 10 ticks \\u2014 EE 1368 strengthening of EE 1328\\u2019s 120 \\u2014 / 1.5x, pursuit cap 2, rise min 56)"', "const10label")
t = rep(t, 'check("F-GAME-33: 119 ticks beyond the radius \\u2014 still engaged"',
  'check("F-GAME-33: one tick short of the disengage bound beyond the radius \\u2014 still engaged"', "lbl119")
t = rep(t, 'check("F-GAME-33: the 120th tick beyond the radius \\u2014 disengaged, clock and memory reset"',
  'check("F-GAME-33: the disengage tick beyond the radius \\u2014 disengaged, clock and memory reset"', "lbl120")
t = rep(t, 'check("F-GAME-33: the restarted count still clears at its own 120th tick"',
  'check("F-GAME-33: the restarted count still clears at its own disengage tick"', "lbl120b")
# remove the superseded grudge-exemption block (EE 1368 removes the exemption)
import re
pat = re.compile(r"\n  \{\n    const \{ s, m \} = engageAt\(\);\n    s\.strikeMonster\(m\);\n    const far = \{ realmId: \"nova\", bx: 101, bz: 25 \};\n    for \(let i = 0; i < 5; i\+\+\) s\.tick\(far\);\n    check\(\"F-GAME-33: a live strike-grudge holds engagement beyond the hard bound.*?\n  \}\n", re.S)
t2, nsub = pat.subn("\n", t)
assert nsub == 1, f"grudge block subs={nsub}"
t = t2

fg424344 = r'''
// --- F-GAME-42/43/44 (EE 1368): flee to safety, safe login, no dead zone ---
// Will's law for the batch: "running away should allow the player to
// be safe" \u2014 the fight loop and aggro management are the focus.
{
  console.log("\n== F-GAME-42: disengage strengthened \u2014 10 ticks, under aggro, hysteresis ==");
  check("F-GAME-42: the strengthened constants stand (break 10 ticks, hysteresis 30 ticks / close 18 cells, guard 60 ticks)",
    DISENGAGE_TICKS === 10 && REENGAGE_TICKS === 30 &&
    REENGAGE_CLOSE_CELLS === 18 && LOGIN_GUARD_TICKS === 60);

  const engageAt2 = () => {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 2, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 12, 12, "surface");
    s.tick({ realmId: "nova", bx: 25, bz: 25 }); // the fox at cell (12, 12)
    return { s, m };
  };
  const FAR30 = { realmId: "nova", bx: 85, bz: 25 }; // the fox at cell (42, 12): 30 cells out

  // Break timing: 9 ticks beyond the radius still engaged, the
  // 10th clears \u2014 and it clears WHILE the grudge burns.
  {
    const { s, m } = engageAt2();
    s.strikeMonster(m); // the grudge burns (aggro, AGGRO_TICKS unchanged)
    for (let i = 0; i < 9; i++) s.tick(FAR30);
    check("F-GAME-42: 9 ticks beyond the radius under a burning grudge \u2014 still engaged",
      m.engaged === true, `beyond=${m.beyondTicks}`);
    s.tick(FAR30);
    check("F-GAME-42: the 10th tick beyond the radius breaks the pursuit EVEN under aggro \u2014 memory untouched (aggro still burns on its own clock)",
      m.engaged === false && m.aggro === true && (m.reengageTicks || 0) > 0,
      `engaged=${m.engaged} aggro=${m.aggro} reengage=${m.reengageTicks}`);
    // Safety holds: 25 more ticks out there \u2014 no pursuit, no strikes.
    s.fightEvents.length = 0;
    for (let i = 0; i < 25; i++) s.tick(FAR30);
    check("F-GAME-42: after the break the fox takes 0 strikes and the thing does not close (it drifts home / rests)",
      s.fightEvents.filter((ev) => ev.monsterId === m.id && ev.damage > 0).length === 0 &&
      Math.hypot(m.gx - 12, m.gy - 12) <= 1, `at=${m.gx},${m.gy}`);
  }

  // Hysteresis: at the radius edge (23 cells \u2014 inside the radius,
  // outside the close bound) the latch stays open through the
  // window; closing inside 18 cells re-engages at once.
  {
    const { s, m } = engageAt2();
    for (let i = 0; i < 10; i++) s.tick(FAR30); // the break
    check("F-GAME-42: the staged break landed (hysteresis window open)",
      m.engaged === false && (m.reengageTicks || 0) > 0);
    const edge = { realmId: "nova", bx: 71, bz: 25 }; // the fox at cell (35, 12): 23 cells out
    for (let i = 0; i < 10; i++) s.tick(edge);
    check("F-GAME-42: hysteresis \u2014 no re-engage at the radius edge during the window",
      m.engaged === false, `reengage=${m.reengageTicks}`);
    s.tick({ realmId: "nova", bx: 59, bz: 25 }); // the fox at cell (29, 12): 17 cells out
    check("F-GAME-42: closing inside 18 cells re-engages at once (the fox's choice to fight)",
      m.engaged === true);
  }

  console.log("\n== F-GAME-43: the login guard ==");
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 14, 12, "surface");
    m.engaged = true; m.fightTicks = 50; // a pre-login engagement, staged
    s.armLoginGuard(12, 12);
    check("F-GAME-43: arming the guard clears a pre-existing engagement at once",
      m.engaged === false && m.fightTicks === 0 && !!s.loginGuard);
    const home = { realmId: "nova", bx: 25, bz: 25 }; // the fox at the login cell (12, 12)
    s.fightEvents.length = 0;
    for (let i = 0; i < 30; i++) s.tick(home);
    check("F-GAME-43: while the guard holds, the staged monster never engages and lands 0 strikes",
      m.engaged === false && !!s.loginGuard &&
      s.fightEvents.filter((ev) => ev.monsterId === m.id && ev.damage > 0).length === 0);
    s.tick({ realmId: "nova", bx: 101, bz: 25 }); // the fox leaves the radius: cell (50, 12)
    check("F-GAME-43: the guard ends the first tick the fox leaves its radius",
      s.loginGuard === null);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 14, 12, "surface");
    s.armLoginGuard(12, 12);
    const home = { realmId: "nova", bx: 25, bz: 25 };
    for (let i = 0; i < LOGIN_GUARD_TICKS; i++) s.tick(home);
    check("F-GAME-43: the guard expires at 60 ticks with the fox still home",
      s.loginGuard === null, `guard=${JSON.stringify(s.loginGuard)}`);
    s.tick(home);
    check("F-GAME-43: after the guard, normal engagement resumes",
      m.engaged === true);
    // Rises are suppressed while it holds (the rise clock forced due).
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0);
    s2.monsters.length = 0;
    s2.armLoginGuard(12, 12);
    s2.tickCount = 5; s2._nextSpawnTick = 5;
    s2.tick(home);
    check("F-GAME-43: no monster rises while the guard holds",
      s2.monsters.length === 0, `monsters=${s2.monsters.length}`);
    const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
    check("F-GAME-43: the view arms the guard at spawn AND at respawn (respawnAtArrival cleared nothing in shipped code)",
      game.includes("sub.armLoginGuard(cellOfBlock(Math.floor(state.pos.x))") &&
      game.includes("sub.armLoginGuard(cellOfBlock(a.x), cellOfBlock(a.z))"));
  }
  {
    // Placement clearing: no Nova scroll-spawn monster stands
    // within the engage radius of the Arrival cell.
    const s = new Subspace();
    for (const [sx, sy] of [[0, 0], [1, 0], [0, 1], [1, 1], [-1, 0], [0, -1], [-1, -1], [1, -1], [-1, 1]]) s.getScroll("nova", sx, sy);
    const acx = Math.floor(ARRIVAL.nova.x / 2), acy = Math.floor(ARRIVAL.nova.z / 2);
    const near = s.monsters.filter((m) => (m.kind === "surface" || m.kind === "husk") &&
      Math.hypot(m.gx - acx, m.gy - acy) < FAMILIAR_RANGE_CELLS);
    check("F-GAME-43: home-realm scroll spawns are cleared 24 cells around Arrival (relocate-or-suppress)",
      near.length === 0, near.map((m) => `${m.gx},${m.gy}`).join(" "));
  }

  console.log("\n== F-GAME-44: minimum separation \u2014 no dead zone in the bubble ==");
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 0, 1); s.getScroll("nova", 1, 1);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 20, 20, "surface");
    const fox = { realmId: "nova", bx: 53, bz: 41 }; // the fox at cell (26, 20), standing
    let shared = 0;
    for (let i = 0; i < 12; i++) { s.tick(fox); if (m.gx === 26 && m.gy === 20) shared++; }
    check("F-GAME-44: over a pursuit to closest approach the monster never shares the fox's cell",
      shared === 0, `shared=${shared} at=${m.gx},${m.gy}`);
    check("F-GAME-44: closest approach holds at the adjacent cell (1 cell = 2 blocks, inside lunge range)",
      Math.max(Math.abs(m.gx - 26), Math.abs(m.gy - 20)) === 1 && m.engaged === true,
      `at=${m.gx},${m.gy}`);
    // The fox's strike at that separation, on the real strikeTarget
    // body extracted from the view: 2 blocks dead ahead lands; the
    // behind-the-eye case (the old co-location miss) is rejected.
    const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
    const src = game.slice(game.indexOf("function strikeTarget()"), game.indexOf("function tryStrike"));
    class V3 {
      constructor(x = 0, y = 0, z = 0) { this.x = x; this.y = y; this.z = z; }
      clone() { return new V3(this.x, this.y, this.z); }
      sub(v) { return new V3(this.x - v.x, this.y - v.y, this.z - v.z); }
      add(v) { return new V3(this.x + v.x, this.y + v.y, this.z + v.z); }
      multiplyScalar(k) { return new V3(this.x * k, this.y * k, this.z * k); }
      dot(v) { return this.x * v.x + this.y * v.y + this.z * v.z; }
      distanceTo(v) { return Math.hypot(this.x - v.x, this.y - v.y, this.z - v.z); }
      applyEuler(e) { const c = Math.cos(e.yaw), sn = Math.sin(e.yaw); const x = this.x * c + this.z * sn, z = -this.x * sn + this.z * c; this.x = x; this.z = z; return this; }
    }
    class Eu { constructor(p, y) { this.yaw = y; } }
    const mons = { alive: true, realmId: "nova", id: 424242 };
    const targetAt = (mp) => new Function("THREE", "state", "sub", "eyePos", "monsterWorldPos", "familiarSeen", "ITEM_DEFS",
      src + "; return strikeTarget();")(
      { Vector3: V3, Euler: Eu }, { weapon: null, pitch: 0, yaw: 0, realm: "nova" },
      { monsters: [mons] }, () => new V3(0, 1.55, 0), () => mp, () => true,
      { lance: { range: 9, damage: 2 }, sword: { range: 6, damage: 1 } });
    check("F-GAME-44: the fox's strike lands on a monster at closest approach dead ahead (2 blocks: ray + 1.3 cylinder)",
      targetAt({ x: 0, y: 0.6, z: -2 }) === mons);
    check("F-GAME-44: a centre behind the eye plane is no target (t < 0) \u2014 the co-location case the separation rule removes",
      targetAt({ x: 0, y: 0.6, z: 2 }) === null);
  }
}

'''
tail = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert t.count(tail) == 1
t = t.replace(tail, fg424344 + "\n" + tail)
save("test3.mjs", t)
print("test3 EE1368 OK")
