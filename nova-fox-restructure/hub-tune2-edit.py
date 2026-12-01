#!/usr/bin/env python3
import sys
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
def rep(s, old, new, n, cnt=1):
    c = s.count(old)
    assert c == cnt, f"{n}: expected {cnt} occurrence(s), found {c} for: {old[:90]!r}"
    return s.replace(old, new)

w = load("world.js")

# ---- constants (PART A port + PART B constants) ----
w = rep(w, "export const FAMILIAR_RANGE_CELLS = 48;",
  "export const FAMILIAR_RANGE_CELLS = 24; // F-GAME-33 (EE 1328): 48 -> 24 \u2014 a thing engages when it is a presence in the fox's vicinity (0.75 scroll), not an unseen claim 1.5 scrolls out", "const-range")
w = rep(w, "export const SEARCH_TICKS = 120; // the pack's brief search at the last known place",
  "export const SEARCH_TICKS = 120; // the pack's brief search at the last known place\n"
  "export const DISENGAGE_TICKS = 120; // F-GAME-33: engaged clears after this many consecutive in-realm ticks beyond the engage radius \u2014 the world's memory has one timescale, SEARCH_TICKS' own\n"
  "export const DISENGAGE_HARD_MULT = 1.5; // F-GAME-33: beyond this multiple of the engage radius, engaged clears at once\n"
  "export const PURSUIT_CAP_CELLS = 2; // F-GAME-33: total pursuit steps per tick \u2014 world speed, aggro, stage and stalker bonuses all compose UNDER this cap, so a running fox (6.8 blocks/s) always outruns a chase (6.15 blocks/s)\n"
  "export const MONSTER_TURN_RAD_PER_TICK = 25 * Math.PI / 180; // F-GAME-41 (EE 1364): a monster's heading may turn at most 25 deg per 650 ms tick \u2014 the fox's run orbit at sword range (5.2 blocks) sweeps 48.7 deg/tick, so a circling fox out-turns every monster and its facing lags the orbit by ~24 deg/tick\n"
  "export const MONSTER_STRIKE_ARC_RAD = Math.PI / 3; // F-GAME-41: a lunge or spit connects only with the fox inside +/-60 deg of the monster's heading (the guardian's own-cell slam is exempt \u2014 an area, not a tracked strike)", "const-new")
w = rep(w, "export const RISE_MIN_CELLS = 34; // a rise lands beyond the farthest sight (4 chunks = 32 cells)",
  "export const RISE_MIN_CELLS = 56; // F-GAME-33: a rise lands 56-66 cells out (this + hash % 11) \u2014 beyond even the old 48-cell engage radius, so a rise is an encounter the fox walks toward, never one already hunting him (was 34: inside the old radius)", "const-rise")

# ---- pure heading helpers (PART B.1) ----
anchor = "export const TRAVERSAL_CELLS = 10; // EE 1023: the traversal lend's reach, in Life cells\n"
helpers = anchor + """
// F-GAME-41 (EE 1364): monster heading \u2014 a state every hunting
// monster carries, in subspace cell space (radians, atan2(dy, dx)
// over cells). Pursuit turns it toward the fox at a capped rate
// and steps along it, so a monster's path curves and can never
// jink or reverse inside a tick; its strikes and its rendered
// facing both read the same heading.
export function angleWrap(a) {
  while (a > Math.PI) a -= 2 * Math.PI;
  while (a <= -Math.PI) a += 2 * Math.PI;
  return a;
}
export function turnHeadingToward(heading, desired, cap = MONSTER_TURN_RAD_PER_TICK) {
  if (heading === null || heading === undefined || !isFinite(heading)) return desired;
  const d = angleWrap(desired - heading);
  if (Math.abs(d) <= cap) return desired;
  return heading + Math.sign(d) * cap;
}
export function headingAimCell(m, dist = 8) {
  return { x: Math.round(m.gx + Math.cos(m.heading) * dist),
           y: Math.round(m.gy + Math.sin(m.heading) * dist) };
}
export function facingErrorRad(m, tx, ty) {
  if (m.heading === null || m.heading === undefined || !isFinite(m.heading)) return 0;
  return Math.abs(angleWrap(Math.atan2(ty - m.gy, tx - m.gx) - m.heading));
}
// The mesh's yaw for a subspace heading: the view's convention is
// atan2(dx, dz) - PI/2 over world axes, and a cell heading's
// (cos, sin) is exactly the (dx, dz) direction it names.
export function monsterMeshYaw(heading) {
  return Math.atan2(Math.cos(heading), Math.sin(heading)) - Math.PI / 2;
}
"""
w = rep(w, anchor, helpers, "helpers")

# ---- haunt comment ----
w = rep(w, """    // haunt radius is FAMILIAR_RANGE_CELLS (48 cells, a scroll and
    // a half): the unit suite convicts anything smaller \u2014 a
    // monster a full scroll away is established to still be coming
    // (press-in test). Fox Vision reads the same constant: the""",
"""    // haunt radius is FAMILIAR_RANGE_CELLS (24 cells since
    // F-GAME-33, three quarters of a scroll): a thing engages
    // when it is a presence in the fox's vicinity, and \u2014 the
    // other half of F-GAME-33 \u2014 engagement now ENDS again (see
    // the disengage block below): outdistance a thing and it
    // lets go, turns home, and can rest and sink like a thing
    // that never engaged. Fox Vision reads the same constant: the""", "haunt-comment")

# ---- engage: heading init + comment ----
w = rep(w, """      // EE 995 (item 9): entering the player's sphere ENGAGES a
      // surface thing of the dark, permanently \u2014 its phase pins to
      // visible, the strike can always find it, and the reaper
      // below will never sink it back. What has found you stays.""",
"""      // EE 995 (item 9): entering the player's sphere ENGAGES a
      // surface thing of the dark \u2014 its phase pins to visible,
      // the strike can always find it, and the reaper below will
      // never sink it back WHILE it stays engaged. F-GAME-33:
      // what has found you stays \u2014 until you leave it behind
      // (the disengage block immediately below).""", "engage-comment")
w = rep(w, """        m.engaged = true;
        m.phase = 0;
        this.log("engage",""",
"""        m.engaged = true;
        m.phase = 0;
        m.heading = Math.atan2(ddy, ddx); // F-GAME-41: the heading is born facing the fox it just found
        this.log("engage",""", "engage-heading")

# ---- disengage block (PART A port) ----
engage_end = """          "the dark thing has entered the fox's sphere \u2014 it will not fade now");
      }
"""
disengage = engage_end + """      // F-GAME-33 (EE 1328): engagement ENDS. A thing the fox has
      // outdistanced \u2014 beyond the engage radius for DISENGAGE_TICKS
      // consecutive ticks, or beyond DISENGAGE_HARD_MULT x the
      // radius at once \u2014 lets go: _disengage clears the latch with
      // its fight clock and the pack's memory, and the branches
      // below then treat it as a thing that never engaged (search
      // memory gone, it drifts home; the reaper may sink it there).
      // The strike-grudge is exempt while it burns: AGGRO_TICKS is
      // unchanged and a grudge cools on its own clock (above), so
      // the count simply waits it out. The count is in-realm only:
      // this block sits below the in-realm continue, so leaving
      // the realm pauses it, exactly as it pauses the fight clock.
      if ((m.kind === "surface" || m.kind === "husk") && m.engaged && !m.aggro) {
        const rr = FAMILIAR_RANGE_CELLS, hard = rr * DISENGAGE_HARD_MULT;
        if (ddx * ddx + ddy * ddy > hard * hard) {
          this._disengage(m);
        } else if (ddx * ddx + ddy * ddy > rr * rr) {
          m.beyondTicks = (m.beyondTicks || 0) + 1;
          if (m.beyondTicks >= DISENGAGE_TICKS) this._disengage(m);
        } else {
          m.beyondTicks = 0;
        }
      }
"""
w = rep(w, engage_end, disengage, "disengage-block")

# ---- generic hunt: no intercept + turn cap + pursuit cap (PART A + B.1/B.2) ----
w = rep(w, """        // EE 1034 (item 3): an engaged or aggroed thing INTERCEPTS \u2014
        // it aims at where the fox is going (his cell plus his last
        // tick's travel), not only where he stands. A STALKER also
        // runs while the fox is far (one step more beyond 6 cells),
        // to arrive on the intercept line; close in, it walks.
        let tx = pcx, ty = pcy;
        if (m.engaged || m.aggro) {
          const pv = this._playerVel || { x: 0, y: 0 };
          tx += pv.x; ty += pv.y;
        }
        let steps = speed + (m.aggro ? 1 : 0) + ((m.fightStage || 0) >= 2 ? 1 : 0); // A2-MONSTER: an Unbound/Molten/Heart-Bared thing pursues a step faster
        if (m.role === "stalker" && ddx * ddx + ddy * ddy > 36) steps += 1;""",
"""        // F-GAME-33: NO INTERCEPT. EE 1034 aimed an engaged or
        // aggroed thing at where the fox was GOING (his cell plus
        // his last tick's travel); a thing now aims at the cell
        // the fox stands on \u2014 a chase that can be dodged is a
        // fight, one that cuts off every line is a tax. A STALKER
        // also runs while the fox is far (one step more beyond 6
        // cells); close in, it walks.
        // F-GAME-41: the aim is then bent through the heading \u2014
        // the heading turns toward the fox's cell by at most
        // MONSTER_TURN_RAD_PER_TICK and the steps run at an aim
        // cell along the heading, so the path curves smoothly
        // (wall-slides preserved: _monsterStep still chooses the
        // step) and can never jink or reverse faster than the cap.
        const tx = pcx, ty = pcy;
        this._turnMonster(m, tx, ty);
        const aim = (m.gx === tx && m.gy === ty) ? { x: tx, y: ty } : headingAimCell(m, 8);
        let steps = speed + (m.aggro ? 1 : 0) + ((m.fightStage || 0) >= 2 ? 1 : 0); // A2-MONSTER: an Unbound/Molten/Heart-Bared thing pursues a step faster
        if (m.role === "stalker" && ddx * ddx + ddy * ddy > 36) steps += 1;
        steps = Math.min(steps, PURSUIT_CAP_CELLS); // F-GAME-33: every modifier composes UNDER the cap \u2014 the total a thing may pursue in one tick, so escape at a run is always a real choice (the husk/snare splits below only ever take steps away)""", "hunt")
w = rep(w, "        for (let step = 0; step < steps; step++) this._monsterStep(m, tx, ty);",
  "        for (let step = 0; step < steps; step++) this._monsterStep(m, aim.x, aim.y);", "hunt-steps")

# ---- rise comment ----
w = rep(w, "    // (34\u201344 cells out since EE 1088 (P-3) \u2014 beyond the farthest sight); the local hunt is capped at five so a",
  "    // (56\u201366 cells since F-GAME-33 \u2014 beyond even the old engage\n    // radius, so it arrives as an encounter, not an ambush); the local hunt is capped at five so a", "rise-comment")

# ---- _disengage + _turnMonster methods ----
search_anchor = "  // EE 1088 (P-3): the search. The pack has lost the fox; it goes to"
methods = """  // F-GAME-33 (EE 1328): let go. The latch, the fight clock and
  // the pack's memory of the fox clear together \u2014 the thing is a
  // never-engaged thing again: it drifts home in the hunt's own
  // else-branch, rests there, and can sink under the reaper's
  // ordinary unwatched rule. Written in the log, like the engage.
  _disengage(m) {
    m.engaged = false;
    m.beyondTicks = 0;
    m.fightTicks = 0;
    m.fightStage = 0;
    m.nextActionTick = 0;
    m.actionSeq = 0;
    m.guardTicks = 0;
    m.mode = null;
    m.lastKnown = null;
    m.searchTicks = 0;
    this.log("disengage", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
      "the fox is gone from its world \u2014 the dark thing lets go and turns for home");
  }

  // F-GAME-41 (EE 1364): turn the monster's heading toward a cell
  // by at most the turn cap. A monster with no heading yet (it has
  // never hunted) takes the desired heading whole \u2014 that is its
  // engagement facing, not a turn. Standing on the target cell
  // turns nothing: there is no direction to face.
  _turnMonster(m, tx, ty) {
    if (tx === m.gx && ty === m.gy) return;
    const desired = Math.atan2(ty - m.gy, tx - m.gx);
    m.heading = turnHeadingToward(m.heading, desired);
  }

""" + search_anchor
w = rep(w, search_anchor, methods, "methods")

# ---- spawnMonster fields ----
w = rep(w, "      engaged: false, // EE 995: latched forever once it enters the fox's sphere",
"""      engaged: false, // EE 995: set once it enters the fox's sphere; F-GAME-33: clears again on disengage (see _disengage)
      beyondTicks: 0, // F-GAME-33: consecutive in-realm ticks spent beyond the engage radius while engaged
      heading: null, // F-GAME-41: the monster's facing in subspace cell space (radians); born on engagement, turned at the cap""", "spawn-fields")

# ---- _fightTick front-arc gate (PART B.3) ----
w = rep(w, """    if (action === "lunge") {""",
"""    // F-GAME-41: the front-arc gate \u2014 a tracked strike (lunge,
    // spit, shadow-spit) connects only with the fox inside
    // +/-MONSTER_STRIKE_ARC_RAD of the monster's heading at the
    // strike tick. A monster with no heading yet has never
    // hunted; it faces its fox by the old rule (error 0). The
    // guardian's slam is NOT here and takes no gate: it is an
    // own-cell 3x3 ground AoE applied in the view (game3.js),
    // avoided by not standing adjacent, not by out-facing it.
    const inArc = facingErrorRad(m, pcx, pcy) <= MONSTER_STRIKE_ARC_RAD + 1e-9;
    if (action === "lunge") {""", "arc-note")
w = rep(w, "      if (dist <= 2) ev.damage = monsterActionDamage(m, 1);",
  "      if (dist <= 2 && inArc) ev.damage = monsterActionDamage(m, 1); // F-GAME-41: distance AND facing", "arc-lunge")
w = rep(w, """      if (dist <= range) {
        ev.damage = monsterActionDamage(m, m.kind === "guardian" ? 2 : 1);""",
"""      if (dist <= range && inArc) { // F-GAME-41: distance AND facing
        ev.damage = monsterActionDamage(m, m.kind === "guardian" ? 2 : 1);""", "arc-spit")

# ---- guardian: header comments, wake heading, stalk, wind/rush (PART B.1/B.2/B.3) ----
w = rep(w, "  //   stalk    \u2014 woken, it comes at the fox (intercept, like the\n  //              hunters) until it stands in slam reach.",
  "  //   stalk    \u2014 woken, it comes at the fox (no intercept \u2014\n  //              F-GAME-41: like the hunters, it aims at the\n  //              fox's current cell through its capped heading)\n  //              until it stands in slam reach.", "guard-comment-stalk")
w = rep(w, "  //   wind/rush (phase 2+) \u2014 after an exposure it lowers, locks its\n  //              line on the fox's cell, and rushes up to 4 cells",
  "  //   wind/rush (phase 2+) \u2014 after an exposure it lowers, locks its\n  //              line from its (capped) heading at rush start \u2014\n  //              never re-aimed mid-rush \u2014 and rushes up to 4 cells", "guard-comment-rush")
w = rep(w, "        m.engaged = true; m.phase = 0;",
  "        m.engaged = true; m.phase = 0;\n        m.heading = Math.atan2(pcy - m.gy, pcx - m.gx); // F-GAME-41: the heading is born facing the fox who woke it", "guard-wake")
w = rep(w, """    if (b.state === "stalk") {
      const pv = this._playerVel || { x: 0, y: 0 };
      const steps = phase === 3 ? 2 : 1;
      for (let s = 0; s < steps; s++) this._monsterStep(m, pcx + pv.x, pcy + pv.y);""",
"""    if (b.state === "stalk") {
      // F-GAME-41: NO INTERCEPT in the stalk either (an extension
      // beyond the EE 1328 delta, which left the Shadow its own
      // intercept) \u2014 it aims at the fox's current cell, through
      // the same capped heading as the generic hunt.
      this._turnMonster(m, pcx, pcy);
      const aim = (m.gx === pcx && m.gy === pcy) ? { x: pcx, y: pcy } : headingAimCell(m, 8);
      const steps = phase === 3 ? 2 : 1;
      for (let s = 0; s < steps; s++) this._monsterStep(m, aim.x, aim.y);""", "guard-stalk")
w = rep(w, """    } else if (b.state === "wind") {
      b.rushDir = { x: Math.sign(pcx - m.gx), y: Math.sign(pcy - m.gy) };
      if (b.t >= 1) { b.state = "rush"; b.t = 0; }""",
"""    } else if (b.state === "wind") {
      // F-GAME-41: while it winds, the Shadow turns at the cap
      // like everything else; the rush direction is taken from
      // that heading at rush start and locked \u2014 no mid-rush
      // re-aim (the rush below reads rushDir only).
      this._turnMonster(m, pcx, pcy);
      if (b.t >= 1) {
        b.rushDir = { x: Math.round(Math.cos(m.heading)), y: Math.round(Math.sin(m.heading)) };
        b.state = "rush"; b.t = 0;
      }""", "guard-wind")
save("world.js", w)
print("world.js OK")

# ---- game3.js: rendered facing follows heading (PART B.4) ----
g = load("game3.js")
g = rep(g, "      mesh.rotation.y = Math.atan2(state.pos.x - p.x, state.pos.z - p.z) - Math.PI / 2;",
"""      // F-GAME-41: the rendered facing IS the subspace heading \u2014
      // the mesh turns as the monster turns (capped), never snaps
      // to the fox per frame. Kinds without a heading (the wisp:
      // stationary, never engages) keep the old face-the-fox yaw.
      if (m.kind !== "wisp" && m.heading !== null && m.heading !== undefined && isFinite(m.heading)) {
        mesh.rotation.y = monsterMeshYaw(m.heading);
      } else {
        mesh.rotation.y = Math.atan2(state.pos.x - p.x, state.pos.z - p.z) - Math.PI / 2;
      }""", "mesh-facing")
save("game3.js", g)
print("game3.js OK")
