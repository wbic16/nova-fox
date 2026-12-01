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

w = load("world.js")

# ---- EE 1368: disengage strengthened + hysteresis + login guard constants ----
w = rep(w, "export const DISENGAGE_TICKS = 120; // F-GAME-33: engaged clears after this many consecutive in-realm ticks beyond the engage radius \u2014 the world's memory has one timescale, SEARCH_TICKS' own",
"""export const DISENGAGE_TICKS = 10; // F-GAME-42 (EE 1368, strengthening EE 1328's 120): engagement clears after this many consecutive in-realm ticks beyond the engage radius \u2014 Will's law: running away should allow the player to be safe, and 120 ticks (~78 s) at pursuit cap vs run speed was safety in name only
export const REENGAGE_TICKS = 30; // F-GAME-42 (EE 1368): after a range disengage, the thing may not re-engage for this many ticks unless the fox closes inside REENGAGE_CLOSE_CELLS \u2014 a hysteresis, so the radius edge cannot flicker the latch
export const REENGAGE_CLOSE_CELLS = 18; // F-GAME-42: 0.75x the engage radius \u2014 closing inside this during the hysteresis window re-engages at once
export const LOGIN_GUARD_TICKS = 60; // F-GAME-43 (EE 1368): the login guard's life in ticks (~39 s), ended early the first tick the fox leaves its radius""", "const-1368")

# ---- constructor: login guard state ----
w = rep(w, "    this.fightEvents = []; // A2-MONSTER: actions/morphs the view applies (hurt, cues)",
"""    this.fightEvents = []; // A2-MONSTER: actions/morphs the view applies (hurt, cues)
    this.loginGuard = null; // F-GAME-43: {x, y, ticksLeft} while the login guard holds, else null (armLoginGuard)""", "ctor-guard")

# ---- armLoginGuard method (placed beside _disengage) ----
w = rep(w, "  // F-GAME-41 (EE 1364): turn the monster's heading toward a cell",
"""  // F-GAME-43 (EE 1368): the login guard. Armed by the view at
  // spawn (game3.js, beside the Arrival placement): for up to
  // LOGIN_GUARD_TICKS the fox's threshold is safe \u2014 engagements
  // targeting him from before the login clear at once, nothing
  // engages, hunts, fights, or rises while it holds (the tick
  // reads this.loginGuard), and it ends the first tick the fox
  // leaves its radius (FAMILIAR_RANGE_CELLS around the login
  // cell) or when its ticks run out, whichever comes first.
  armLoginGuard(cx, cy) {
    this.loginGuard = { x: cx, y: cy, ticksLeft: LOGIN_GUARD_TICKS };
    for (const m of this.monsters) {
      if ((m.kind === "surface" || m.kind === "husk") && m.engaged) this._disengage(m);
    }
    this.log("login-guard", `${cx * 2 + 1},${cy * 2 + 1}`,
      "the fox arrives under guard \u2014 the threshold holds while he finds his feet");
  }

  // F-GAME-41 (EE 1364): turn the monster's heading toward a cell""", "arm-guard")

# ---- _disengage: hysteresis state ----
w = rep(w, """  _disengage(m) {
    m.engaged = false;
    m.beyondTicks = 0;""",
"""  _disengage(m) {
    m.engaged = false;
    m.beyondTicks = 0;
    m.reengageTicks = REENGAGE_TICKS; // F-GAME-42: the hysteresis window opens with the break""", "disengage-hyst")

# ---- spawnMonster: reengageTicks field ----
w = rep(w, "      beyondTicks: 0, // F-GAME-33: consecutive in-realm ticks spent beyond the engage radius while engaged",
"""      beyondTicks: 0, // F-GAME-33: consecutive in-realm ticks spent beyond the engage radius while engaged
      reengageTicks: 0, // F-GAME-42: ticks left in the post-disengage hysteresis window (0 = free to engage)""", "spawn-reengage")

# ---- disengage block: EE 1368 (aggro exemption removed, aggro-only covered) ----
w = rep(w, """      // The strike-grudge is exempt while it burns: AGGRO_TICKS is
      // unchanged and a grudge cools on its own clock (above), so
      // the count simply waits it out. The count is in-realm only:""",
"""      // EE 1368 (F-GAME-42) STRENGTHENING: the range break applies
      // EVEN WHILE the strike-grudge burns \u2014 a4cda5f exempted
      // aggro, and at the pursuit cap that exemption held a fleeing
      // fox in a fight for the grudge's whole 300 ticks. Aggro
      // memory itself is untouched (AGGRO_TICKS unchanged, the
      // grudge flag keeps its own clock); it may remember the fox,
      // it may not hold a pursuit: _disengage gates pursuit behind
      // the REENGAGE_TICKS hysteresis. The count is in-realm only:""", "disengage-comment")
w = rep(w, "      if ((m.kind === \"surface\" || m.kind === \"husk\") && m.engaged && !m.aggro) {",
  "      if ((m.kind === \"surface\" || m.kind === \"husk\") && (m.engaged || m.aggro)) {", "disengage-cond")

# ---- tick: guard bookkeeping before the monster loop ----
w = rep(w, "    this._gummyTick(player); // wg9: gummy bears wander / amble away \\u2014 no fight state is touched\n    const speed = this.monsterSpeed();",
"""    this._gummyTick(player); // wg9: gummy bears wander / amble away \u2014 no fight state is touched
    // F-GAME-43: the login guard's life \u2014 it ends the first tick
    // the fox leaves its radius, or when its ticks run out.
    let guardOn = false;
    if (player && this.loginGuard) {
      const g = this.loginGuard;
      const gdx = cellOfBlock(player.bx) - g.x, gdy = cellOfBlock(player.bz) - g.y;
      if (gdx * gdx + gdy * gdy > FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS ||
          --g.ticksLeft <= 0) this.loginGuard = null;
      guardOn = !!this.loginGuard;
    }
    const speed = this.monsterSpeed();""", "guard-book")

# ---- heldOff computation + engage gate + hunt/fight gates ----
w = rep(w, """      if (m.kind === "guardian") { if (m.engaged || m.aggro) this._fightTick(m, pcx, pcy); this._guardianTick(m, pcx, pcy); continue; }""",
"""      if (m.kind === "guardian") { if (m.engaged || m.aggro) this._fightTick(m, pcx, pcy); this._guardianTick(m, pcx, pcy); continue; }
      // F-GAME-42 (EE 1368): the hysteresis window \u2014 while it
      // runs, the thing neither engages, hunts, nor fights the
      // fox, unless the fox closes inside REENGAGE_CLOSE_CELLS,
      // which clears the window on the spot (his choice to fight).
      let heldOff = false;
      if (m.kind === "surface" || m.kind === "husk") {
        if ((m.reengageTicks || 0) > 0) {
          if (ddx * ddx + ddy * ddy <= REENGAGE_CLOSE_CELLS * REENGAGE_CLOSE_CELLS) m.reengageTicks = 0;
          else m.reengageTicks--;
        }
        heldOff = (m.reengageTicks || 0) > 0;
      }""", "heldoff")
w = rep(w, """      if ((m.kind === "surface" || m.kind === "husk") && !m.engaged &&
          ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS) {""",
"""      if ((m.kind === "surface" || m.kind === "husk") && !m.engaged && !heldOff && !guardOn &&
          ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS) {""", "engage-gate")
# after the disengage block, a fresh break holds off the rest of this tick too
w = rep(w, """      // EE 1023 (item 3): an aggroed thing hunts from ANY range \u2014
      // the haunt radius is for the unprovoked \u2014 and steps faster.
      if (ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS || m.aggro) {""",
"""      if ((m.reengageTicks || 0) > 0) heldOff = true; // a break this tick holds off this tick's hunt too
      // EE 1023 (item 3): an aggroed thing hunts from ANY range \u2014
      // the haunt radius is for the unprovoked \u2014 and steps faster.
      // F-GAME-42/43 gates: not while held off by the hysteresis,
      // and not while the login guard holds.
      if ((ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS || m.aggro) && !heldOff && !guardOn) {""", "hunt-gate")
w = rep(w, "      if (m.engaged || m.aggro) this._fightTick(m, pcx, pcy);\n    }",
  "      if ((m.engaged || m.aggro) && !heldOff && !guardOn) this._fightTick(m, pcx, pcy);\n    }", "fight-gate")

# ---- rises suppressed while the guard holds ----
w = rep(w, "    if (player && !this.transitPocket) {",
  "    if (player && !this.transitPocket && !guardOn) { // F-GAME-43: nothing rises while the login guard holds", "rise-gate")

# ---- F-GAME-44: minimum separation in _monsterStep + the rush ----
w = rep(w, """    for (const a of axes) {
      if (a.x === 0 && a.y === 0) continue;
      const nx = m.gx + a.x, ny = m.gy + a.y;""",
"""    for (const a of axes) {
      if (a.x === 0 && a.y === 0) continue;
      const nx = m.gx + a.x, ny = m.gy + a.y;
      // F-GAME-44 (EE 1368): minimum separation \u2014 a step may
      // never land on the fox's own cell. The refusal sits in the
      // one step discipline every movement path shares (pursuit,
      // search, drift home, the guardian's stalk alike \u2014 the
      // simpler uniform rule, stated in the MR), so a monster
      // holds at the adjacent cell: 1 cell = 2 blocks, inside the
      // 2-cell lunge range, where combat and the fox's strike
      // both still reach.
      if (this._playerCell && nx === this._playerCell.x && ny === this._playerCell.y) continue;""", "separation")
w = rep(w, """      for (let s = 0; s < 4; s++) {
        const nx = m.gx + d.x, ny = m.gy + d.y;
        if (!this._monsterPassable(m, nx, ny)) break;""",
"""      for (let s = 0; s < 4; s++) {
        const nx = m.gx + d.x, ny = m.gy + d.y;
        if (this._playerCell && nx === this._playerCell.x && ny === this._playerCell.y) break; // F-GAME-44: the rush also holds off the fox's own cell
        if (!this._monsterPassable(m, nx, ny)) break;""", "rush-separation")
save("world.js", w)
print("world.js EE1368 OK")

# ---- game3.js: arm the guard at spawn ----
g = load("game3.js")
g = rep(g, """state.pos.set(ARRIVAL.nova.x + 0.5, heightAt("nova", ARRIVAL.nova.x, ARRIVAL.nova.z) + 1.01, ARRIVAL.nova.z + 0.5);
state.realmSince = performance.now(); // the spawn realm is "entered" now (demo18)""",
"""state.pos.set(ARRIVAL.nova.x + 0.5, heightAt("nova", ARRIVAL.nova.x, ARRIVAL.nova.z) + 1.01, ARRIVAL.nova.z + 0.5);
sub.armLoginGuard(cellOfBlock(Math.floor(state.pos.x)), cellOfBlock(Math.floor(state.pos.z))); // F-GAME-43: Arrival is a safe threshold at login \u2014 the guard holds the spawn's radius while the fox finds his feet
state.realmSince = performance.now(); // the spawn realm is "entered" now (demo18)""", "game3-guard")
save("game3.js", g)
print("game3.js EE1368 OK")
