import pathlib
p = pathlib.Path.home() / "nf-build-ee1736/builds/demo169/world.js"
s = p.read_text()

def rep(old, new, n=1):
    global s
    assert s.count(old) == n, f"anchor count {s.count(old)} != {n}: {old[:80]!r}"
    s = s.replace(old, new)

# 1) Aeff becomes mutable so the Long-Ears layer can requantize it.
rep("    const Aeff = honey ? A * honeybearAccelFactor(m._honeybearStep || 0) : A;",
    "    let Aeff = honey ? A * honeybearAccelFactor(m._honeybearStep || 0) : A;\n"
    "    // THE LONG-EARS (F-GAME-90 slice 4): the pillar kind's binary\n"
    "    // layer state for this call (see the stride gate below, after\n"
    "    // the ceiling clamp, and the Long-Ears measures block).\n"
    "    const longEars = m.kind === \"pillar\" && !opts.hunt;\n"
    "    let leStride = false;")

# 2) The binary stride gate, after the desired-velocity ceiling clamp.
rep("""    const dMag = Math.hypot(Dx, Dy);
    if (dMag > MONSTER_SPEED_CEILING && dMag > 1e-12) {
      Dx *= MONSTER_SPEED_CEILING / dMag; Dy *= MONSTER_SPEED_CEILING / dMag;
    }""",
"""    const dMag = Math.hypot(Dx, Dy);
    if (dMag > MONSTER_SPEED_CEILING && dMag > 1e-12) {
      Dx *= MONSTER_SPEED_CEILING / dMag; Dy *= MONSTER_SPEED_CEILING / dMag;
    }
    // THE LONG-EARS: BINARY motion on the pillar's NON-HUNT gaits
    // (drift home, search, the held-state settle) — accel 0 or the
    // ceiling rate, nothing between. Stillness is the default: at
    // rest with nothing asked, the rate is 0 and the body does not
    // spool. A translation is exactly ONE stride: from rest, the
    // desired velocity becomes the ceiling velocity toward the
    // target (longearsStrideVelocity; a final approach inside one
    // cell keeps its tapered desired, so the stride lands ON the
    // target, never past it) at the ceiling accel rate, so the body
    // reaches it within the tick; the stride then spends itself and
    // LONGEARS_REST_TICKS of stillness must pass before another can
    // begin. While resting, or while a carried velocity (a recoil
    // kick writes velocity only, F-GAME-96) is still on the body,
    // the desired is zeroed and the rate is the ceiling rate — the
    // body brakes to stillness inside one tick, never a gait. The
    // HUNT path (opts.hunt) is deliberately NOT gated: the shipped
    // pillar fight stands unchanged (EE 1731 design pins it), and
    // the F-GAME-33/51/97 hunt, pursuit and snare pins measure
    // exactly that shipped spool on this kind. Nothing here writes
    // a position: the stride's displacement integrates through the
    // constraint pass below (_monsterEnterable: the F-GAME-44
    // bubble plus _monsterPassable), so no stride crosses a wall
    // or occupied ground — a refused stride is spent against it
    // and the stillness follows all the same.
    if (longEars) {
      const spLE = Math.hypot(m.vx, m.vy);
      if (dMag <= 1e-12) {
        Aeff = longearsBinaryAccel(spLE > 1e-12); // moving: binary stop; still: accel 0
      } else if ((m._longearsRestTicks || 0) > 0) {
        m._longearsRestTicks--;
        Dx = 0; Dy = 0; Aeff = longearsBinaryAccel(true); // the stillness between strides
      } else if (spLE <= 1e-12) {
        if (dMag >= 1) { const sv = longearsStrideVelocity(Dx, Dy); Dx = sv.x; Dy = sv.y; }
        Aeff = longearsBinaryAccel(true); leStride = true; // THE stride: one tick at ceiling
      } else {
        Dx = 0; Dy = 0; Aeff = longearsBinaryAccel(true); // a carried velocity dies binary
      }
    }""")

# 3) After integration: a spent stride starts the stillness.
rep('    if (m.kind === "surface") honeybearAdvanceSteps(m, movedCells);',
    '    if (m.kind === "surface") honeybearAdvanceSteps(m, movedCells);\n'
    '    // THE LONG-EARS: a stride that integrated (or was refused by\n'
    '    // the constraint pass) is spent — the stillness follows.\n'
    '    if (leStride) m._longearsRestTicks = LONGEARS_REST_TICKS;')

# 4) The measures block, after the Honeybear block.
rep("\n\n// THE BRACEHOLD: its own pace",
"""
// THE LONG-EARS (F-GAME-90 slice 4, EE 1731 design): the pillar
// redesigned per MONSTER-REDESIGN-UNCANNY §3.4 — Oswald, the Lucky
// Rabbit of the 1927–1928 cartoons (public domain): long ears at
// pillar height, a white face, a monument's body. Ni-Knight's
// pillar is a rabbit who stood still too long. The wrongness is
// measured, and the measures live here as named constants + pure
// helpers so the suite can pin them exactly. The kind id stays
// "pillar" — its hp 3, FIGHT_STAGE_TICKS [10, 20], stage names
// [Flagged, Posted, Pillared], MONSTER_ACTIONS [guard, lunge,
// spit], FIGHT_ACTION_BASE_TICKS 6, spit range 11, pillarRises
// 1-in-4 before the bracehold branch, phase!=2 visibility,
// carriable, cap-counted, scar-only drops are untouched; this is
// its body, ears, eyes, motion and voice, rebuilt with care.
// Teaching addition (§3.4): stillness is a posture, not an absence.
// --- The ears move INDEPENDENTLY: one tracks the fox, one tracks
// BEHIND the fox, each with its own lag (0.3 s / 0.9 s). The view
// samples the two target yaws every frame; each ear wears the yaw
// its target had lagMs ago (longearsLaggedYaw).
export const LONGEARS_EAR_FOX_LAG_MS = 300; // 0.3 s, exactly as designed
export const LONGEARS_EAR_BEHIND_LAG_MS = 900; // 0.9 s, exactly as designed
export function longearsEarLagMs(ear) { return ear === "behind" ? LONGEARS_EAR_BEHIND_LAG_MS : LONGEARS_EAR_FOX_LAG_MS; }
export function longearsEarTarget(ear) { return ear === "behind" ? "behind" : "fox"; } // the target discipline: one ear on the fox, one behind him
export const LONGEARS_BEHIND_CELLS = 3; // the behind ear's mark: 3 cells behind the fox, on his facing line
export function longearsBehindPoint(fox, fwd, dist) {
  return { x: fox.x - fwd.x * dist, z: fox.z - fwd.z * dist };
}
export function longearsLaggedYaw(samples, nowMs, lagMs) {
  if (!samples || !samples.length) return null;
  const t = (nowMs || 0) - (lagMs || 0);
  let yaw = samples[0].yaw;
  for (const sm of samples) { if (sm.t <= t) yaw = sm.yaw; else break; }
  return yaw;
}
// --- Face/eyes: the white 1928 face, eyes as two vertical ovals.
// The eyes close TOP-DOWN on the left, BOTTOM-UP on the right —
// the directions are named constants the mesh's lids are built
// from and the sync wears. The close itself is one slow blink on
// its own cycle (both eyes close together in time; only the
// DIRECTION differs — the asymmetry is the wrongness).
export const LONGEARS_FACE_D = 0.62; // the white face's diameter, local units
export const LONGEARS_LEFT_EYE_CLOSE_DIR = "top-down"; // the left eye closes top-down
export const LONGEARS_RIGHT_EYE_CLOSE_DIR = "bottom-up"; // the right eye closes bottom-up
export const LONGEARS_BLINK_CYCLE_MS = 4700; // one slow blink cycle
export const LONGEARS_BLINK_CLOSE_MS = 280; // the close's own window inside the cycle
export function longearsEyeClose(tMs) {
  const ph = (((tMs || 0) % LONGEARS_BLINK_CYCLE_MS) + LONGEARS_BLINK_CYCLE_MS) % LONGEARS_BLINK_CYCLE_MS;
  const f = ph < LONGEARS_BLINK_CLOSE_MS ? Math.sin(ph / LONGEARS_BLINK_CLOSE_MS * Math.PI) : 0;
  return { left: f, right: f, leftDir: LONGEARS_LEFT_EYE_CLOSE_DIR, rightDir: LONGEARS_RIGHT_EYE_CLOSE_DIR };
}
// The face is lit as if by a source that is not in the realm: its
// materials stand outside the glimpse fade's list (the view builds
// them directly), and this helper is the presentation split — any
// body presence at all carries a fully lit face.
export function longearsFaceOpacity(bodyOpacity) { return bodyOpacity > 0 ? 1 : 0; }
// --- Motion: BINARY — accel 0 or ceiling, nothing between. The
// body is pillar-still for minutes; only the ears and eyes move.
// When he finally moves, the whole body translates at ceiling for
// exactly one stride, then stillness again. Composition inside
// the shipped accel model (F-GAME-51): the gate in _monsterMove
// requantizes the rate and the desired velocity on the pillar's
// NON-HUNT gaits only, downstream of monsterAccelFor (which still
// reads the shipped default 1.0 for this kind — no MONSTER_ACCEL
// entry is added) and upstream of the desired-velocity ceiling
// clamp's own discipline (the stride desired IS the active
// ceiling, so no ceiling can be exceeded) and the constraint
// pass, which still decides every cell the body enters. The hunt
// — the fight's own movement, the lunge and the post — spools
// exactly as shipped: fight timing pins are unaltered.
export const LONGEARS_REST_TICKS = 6; // the stillness between strides, in world ticks
export function longearsBinaryAccel(striding) { return striding ? MONSTER_SPEED_CEILING : 0; } // 0 or the ceiling rate — nothing between
export function longearsStrideVelocity(dx, dy) {
  const mag = Math.hypot(dx, dy);
  if (!(mag > 1e-12)) return { x: 0, y: 0 };
  return { x: dx / mag * MONSTER_SPEED_CEILING, y: dy / mag * MONSTER_SPEED_CEILING }; // at ceiling, in the asked direction
}
// --- Sound: nothing at range. Inside 6 cells, a very quiet
// ticking — TWO ticks, never three, at the ears' lag interval:
// the tick offsets ARE the two ear lags.
export const LONGEARS_TICK_RANGE_CELLS = 6; // inside 6 cells, and only inside
export const LONGEARS_TICK_COUNT = 2; // two ticks, never three
export const LONGEARS_TICK_HZ = 2100; // a small dry tick
export const LONGEARS_TICK_GAIN = 0.05; // very quiet
export const LONGEARS_TICK_CYCLE_MS = 3600; // the ticking's own slow cycle
export function longearsTickOffsetsMs() { return [LONGEARS_EAR_FOX_LAG_MS, LONGEARS_EAR_BEHIND_LAG_MS]; } // exactly two offsets: the ears' lag interval
export function longearsTickAudible(distCells) {
  return distCells !== null && distCells !== undefined && isFinite(distCells) && distCells <= LONGEARS_TICK_RANGE_CELLS;
}
// --- The ears' build measure: two black columns at pillar height.
export const LONGEARS_EAR_H = 1.15; // each ear column's height above the head, local units

// THE BRACEHOLD: its own pace""")

p.write_text(s)
print("world.js edited OK", len(s))
