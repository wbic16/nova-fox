#!/usr/bin/env python3
"""F-GAME-97 patcher for demo132 (world.js, game3.js). Exact-anchor, count-asserted."""
import sys

def patch(path, pairs):
    src = open(path).read()
    for old, new, n in pairs:
        c = src.count(old)
        assert c == n, f"{path}: anchor count {c} != {n} for: {old[:80]!r}"
        src = src.replace(old, new)
    open(path, "w").write(src)
    print(f"{path}: {len(pairs)} edits ok")

D = sys.argv[1]

# ---------------- world.js ----------------
patch(f"{D}/world.js", [
    # 1. constants + stance predicate after monsterMeshYaw
    ("""export function monsterMeshYaw(heading) {
  return Math.atan2(Math.cos(heading), Math.sin(heading)) - Math.PI / 2;
}""",
     """export function monsterMeshYaw(heading) {
  return Math.atan2(Math.cos(heading), Math.sin(heading)) - Math.PI / 2;
}
// F-GAME-97 (EE 1616): THREAT PRESENTATION — stance + approach constants.
// The stance is a pure read of the fight state: it is active exactly
// while a monster is engaged or aggroed and NOT inside the
// post-disengage hysteresis window (F-GAME-42), so it enters on
// engage and exits on disengage with no state of its own to drift.
export const THREAT_LEAN_RAD = 0.18; // the lean-in toward the fox, in the mesh's z-tilt terms
export const THREAT_CROUCH_FRAC = 0.12; // the lowered posture: scale.y taken off while the stance holds
export const THREAT_LEAN_SHIFT = 0.14; // the mesh's forward shift along its heading (world units)
export const THREAT_STANCE_BOSS_FACTOR = 0.5; // the guardian is rooted: half stance, like its flinch/recoil factors
export function monsterThreatStance(m) {
  const rest = { active: false, leanRad: 0, crouchFrac: 0, shift: 0 };
  if (!m || m.kind === "wisp") return rest; // the wisp never engages; it keeps its shipped face
  if (!(m.engaged || m.aggro)) return rest;
  if ((m.reengageTicks || 0) > 0) return rest; // disengaged: presentation is shipped behaviour again
  // THE WHISTLER: its menace is stillness (F-GAME-90) — the stance is
  // active (facing tracks, above) with every motion term at zero.
  if (m.kind === "flicker") return { active: true, leanRad: 0, crouchFrac: 0, shift: 0 };
  const f = m.kind === "guardian" ? THREAT_STANCE_BOSS_FACTOR : 1;
  return { active: true, leanRad: THREAT_LEAN_RAD * f, crouchFrac: THREAT_CROUCH_FRAC * f, shift: THREAT_LEAN_SHIFT * f };
}
// F-GAME-97: the approach dynamics, named. COMMITTED LINE: while a
// monster hunts an engaged/aggro fight, its aim cell is a commit
// target captured from the fox's cell and held — re-captured only
// when the fox has moved COMMIT_RECAPTURE_CELLS from the captured
// cell, when COMMIT_TICKS expire, or at close range (<= 2 cells,
// where it re-captures every tick: direct aim as shipped). STALKER'S
// PAUSE: a stalker, once per engagement, plants for
// STALK_PAUSE_TICKS when its distance to the fox first enters the
// [MIN, MAX] mid-range band, then closes on its committed line.
// Neither dynamic ever raises a desired velocity: the commit only
// chooses WHICH cell is aimed at, and the pause only ever sets pace 0.
export const COMMIT_TICKS = 8;
export const COMMIT_RECAPTURE_CELLS = 2;
export const STALK_PAUSE_TICKS = 3;
export const STALK_PAUSE_MIN_CELLS = 5;
export const STALK_PAUSE_MAX_CELLS = 8;""", 1),

    # 2. engage birth resets approach state
    ("""        m.engaged = true;
        m.phase = 0;
        m.heading = Math.atan2(ddy, ddx); // F-GAME-41: the heading is born facing the fox it just found""",
     """        m.engaged = true;
        m.phase = 0;
        m.heading = Math.atan2(ddy, ddx); // F-GAME-41: the heading is born facing the fox it just found
        m.commitTx = null; m.commitTy = null; m.commitTicks = 0; // F-GAME-97: a fresh engagement starts a fresh committed line
        m.stalkPauseTicks = 0; m.stalkPaused = false; // F-GAME-97: and may take its stalker's pause again""", 1),

    # 3. facedThisTick declaration before the hunt branch
    ("""      if ((ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS || m.aggro) && !heldOff && !guardOn) {""",
     """      let facedThisTick = false; // F-GAME-97: single-turn discipline — the heading turns at most once per tick, at the F-GAME-41 cap
      if ((ddx * ddx + ddy * ddy <= FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS || m.aggro) && !heldOff && !guardOn) {""", 1),

    # 4. hunt turn targets the fox (flicker transit included); movement aim unchanged
    ("""        this._turnMonster(m, tx, ty);""",
     """        this._turnMonster(m, flickerTransit ? pcx : tx, flickerTransit ? pcy : ty); // F-GAME-97: FACING turns toward the fox's own cell — for a bursting flicker that is NOT its movement aim (the burst still runs at the captured target below; movement never read the heading), so an engaged thing's front tracks the fox even in transit
        facedThisTick = true;""", 1),

    # 5. approach dynamics at the hunt move
    ("""        this._monsterMove(m, tx, ty, pace, { hunt: true });""",
     """        // F-GAME-97 APPROACH: the committed line and the stalker's
        // pause, inside the shipped accel model. The aim cell is the
        // commit target (see the constants); the pause sets pace 0
        // through this same move, so the body brakes inside the
        // model and its facing (turned above) keeps tracking. The
        // flicker is exempt: its burst/stop beat is its own pinned
        // approach, and its pace above is already its transit pace.
        let aimTx = tx, aimTy = ty, movePace = pace;
        if (m.kind !== "flicker" && (m.engaged || m.aggro)) {
          this._monsterKinematics(m);
          const f97dist = Math.hypot(pcx - m.px, pcy - m.py);
          if (m.role === "stalker" && !m.stalkPaused &&
              f97dist >= STALK_PAUSE_MIN_CELLS && f97dist <= STALK_PAUSE_MAX_CELLS) {
            m.stalkPaused = true; m.stalkPauseTicks = STALK_PAUSE_TICKS;
          }
          if ((m.stalkPauseTicks || 0) > 0) {
            m.stalkPauseTicks--; movePace = 0;
          } else {
            if (m.commitTx === null || m.commitTx === undefined || (m.commitTicks || 0) <= 0 ||
                Math.hypot(pcx - m.commitTx, pcy - m.commitTy) >= COMMIT_RECAPTURE_CELLS || f97dist <= 2) {
              m.commitTx = pcx; m.commitTy = pcy; m.commitTicks = COMMIT_TICKS;
            } else m.commitTicks--;
            aimTx = m.commitTx; aimTy = m.commitTy;
          }
        }
        this._monsterMove(m, aimTx, aimTy, movePace, { hunt: true });""", 1),

    # 6. facing pass before the fight clock
    ("""      // A2-MONSTER: the fight clock — an engaged or aggroed thing""",
     """      // F-GAME-97 FACING PASS: a monster the hunt branch did not
      // already turn this tick — one holding/fighting in the
      // disengage window beyond the engage radius, or searching
      // while still engaged — still turns its heading toward the
      // fox, at the same cap, never twice in a tick. It never
      // pursues: facing is presentation, and F-GAME-42's held-off
      // and F-GAME-43's guard windows are respected exactly.
      if (!facedThisTick && (m.engaged || m.aggro) && !heldOff && !guardOn) this._turnMonster(m, pcx, pcy);
      // A2-MONSTER: the fight clock — an engaged or aggroed thing""", 1),

    # 7. _disengage clears approach state
    ("""    m.mode = null;
    m.lastKnown = null;
    m.searchTicks = 0;""",
     """    m.mode = null;
    m.lastKnown = null;
    m.searchTicks = 0;
    m.commitTx = null; m.commitTy = null; m.commitTicks = 0; // F-GAME-97: the committed line lets go with the fight
    m.stalkPauseTicks = 0; m.stalkPaused = false; // F-GAME-97: the pause is spent with the engagement""", 1),

    # 8. spawn fields
    ("""      heading: null, // F-GAME-41: the monster's facing in subspace cell space (radians); born on engagement, turned at the cap""",
     """      heading: null, // F-GAME-41: the monster's facing in subspace cell space (radians); born on engagement, turned at the cap
      commitTx: null, commitTy: null, commitTicks: 0, // F-GAME-97: the committed approach line (aim cell + ticks left)
      stalkPauseTicks: 0, stalkPaused: false, // F-GAME-97: the stalker's mid-range pause (ticks left; whether this engagement has taken it)""", 1),

    # 9-11. guardian held states turn (facing only)
    ("""      this._monsterSettle(m); // F-GAME-51: held — it plants its feet and its velocity dies inside the tell""",
     """      this._turnMonster(m, pcx, pcy); // F-GAME-97: facing tracks the fox even while held — presentation only, the tell's timing is untouched
      this._monsterSettle(m); // F-GAME-51: held — it plants its feet and its velocity dies inside the tell""", 1),
    ("""      this._monsterSettle(m); // F-GAME-51: held
      b.state = "exposed"; b.t = 0;""",
     """      this._turnMonster(m, pcx, pcy); // F-GAME-97: facing tracks the fox even while held — presentation only
      this._monsterSettle(m); // F-GAME-51: held
      b.state = "exposed"; b.t = 0;""", 1),
    ("""      this._monsterSettle(m); // F-GAME-51: held
      if (b.t >= (phase === 3 ? 2 : 3)) {""",
     """      this._turnMonster(m, pcx, pcy); // F-GAME-97: facing tracks the fox even while held — presentation only
      this._monsterSettle(m); // F-GAME-51: held
      if (b.t >= (phase === 3 ? 2 : 3)) {""", 1),
])

# ---------------- game3.js ----------------
patch(f"{D}/game3.js", [
    # cuteMotion gate: engaged things never charm
    ("""  if (m.aggro || state.transit || now < state.introUntil) return;""",
     """  if (m.aggro || m.engaged || state.transit || now < state.introUntil) return; // F-GAME-97: an ENGAGED thing never charms either — the neighbour-turn and the twirl below override the mesh yaw the heading just set, which is the face-away defect in the view""", 1),

    # stance application after the heading yaw
    ("""      if (m.kind !== "wisp" && m.heading !== null && m.heading !== undefined && isFinite(m.heading)) {
        mesh.rotation.y = monsterMeshYaw(m.heading);
      } else {
        mesh.rotation.y = Math.atan2(state.pos.x - p.x, state.pos.z - p.z) - Math.PI / 2;
      }""",
     """      if (m.kind !== "wisp" && m.heading !== null && m.heading !== undefined && isFinite(m.heading)) {
        mesh.rotation.y = monsterMeshYaw(m.heading);
      } else {
        mesh.rotation.y = Math.atan2(state.pos.x - p.x, state.pos.z - p.z) - Math.PI / 2;
      }
      // F-GAME-97 STANCE: an engaged thing stands to fight — leaned
      // toward the fox (the mesh's front is +x local, so the lean is
      // a negative z-tilt of the top toward the front), lowered, and
      // shifted a step along its heading. Every term comes from the
      // pure monsterThreatStance read, so a thing that is not in a
      // fight is posed exactly as shipped. The lean is applied with
      // -= so a strike flinch's own rotation.z (F-GAME-95, assigned
      // earlier in this sync) ADDS with it in the merged build; the
      // crouch multiplies scale.y alongside the recoil squash and
      // the flinch pulse; the shift adds to the mesh position the
      // recoil/flinch offsets already wrote. The Whistler's stance
      // terms are all zero — his stillness is untouched.
      const stance97 = monsterThreatStance(m);
      if (stance97.active) {
        mesh.rotation.z -= stance97.leanRad;
        mesh.scale.y *= (1 - stance97.crouchFrac);
        if (stance97.shift > 0 && m.heading !== null && m.heading !== undefined && isFinite(m.heading)) {
          mesh.position.x += Math.cos(m.heading) * stance97.shift;
          mesh.position.z += Math.sin(m.heading) * stance97.shift;
        }
      }""", 1),
])
print("ALL PATCHES OK")
