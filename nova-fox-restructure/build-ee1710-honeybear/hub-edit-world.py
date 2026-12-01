#!/usr/bin/env python3
from pathlib import Path
p = Path.home() / "nf-build-ee1710/builds/demo163/world.js"
s = p.read_text(encoding="utf-8")

def rep(old, new, n=1):
    global s
    assert s.count(old) == n, f"anchor count {s.count(old)} != {n}: {old[:80]!r}"
    s = s.replace(old, new, n)

# 1) _monsterMove: honey accel/decel compose inside the shipped model.
rep(
"""    const A = opts.accel !== undefined ? opts.accel : monsterAccelFor(m);""",
"""    const A = opts.accel !== undefined ? opts.accel : monsterAccelFor(m);
    // THE HONEYBEAR (F-GAME-90 slice 3): the surface kind's rate
    // carries the honey measures — honeybearAccelFactor (defined
    // with the Honeybear measures below; function declarations
    // hoist, its constants are read at call time) scales the rate
    // per step: honey-slow on a plain step, slower still on the
    // hitch step. It only ever LOWERS the forward rate, and the
    // heavy decel (HONEYBEAR_DECEL_FACTOR, at the par clamp below)
    // only ever raises the rate at which velocity dies toward a
    // slower desired velocity — neither writes a position, neither
    // changes a desired velocity's direction, and the EE 1427/1429
    // desired-velocity ceiling clamp below stands untouched.
    const Aeff = m.kind === "surface" ? A * honeybearAccelFactor(m._honeybearStep || 0) : A;""")

rep(
"""      const parC = Math.max(-A, Math.min(A, par));""",
"""      const parC = Math.max(-(m.kind === "surface" ? Aeff * HONEYBEAR_DECEL_FACTOR : Aeff), Math.min(Aeff, par)); // THE HONEYBEAR: heavy decel — the backward clamp is DECEL_FACTOR x his own (already honey-slow) rate, so he stops like a dropped weight while starting like wading""")

rep(
"""      const am = Math.hypot(ax, ay);
      if (am > A && am > 1e-12) { ax *= A / am; ay *= A / am; }""",
"""      const am = Math.hypot(ax, ay);
      if (am > Aeff && am > 1e-12) { ax *= Aeff / am; ay *= Aeff / am; }""")

rep(
"""    if (m.kind === "guardian") captainAdvanceStride(m, movedCells);""",
"""    if (m.kind === "guardian") captainAdvanceStride(m, movedCells);
    // THE HONEYBEAR: the step ledger advances by the distance the
    // constraint pass actually let the body travel — a step the
    // wall refused is not a step taken, so the hitch can never
    // change WHICH cells are enterable, only how fast the body
    // accelerates toward them (see the Honeybear block below).
    if (m.kind === "surface") honeybearAdvanceSteps(m, movedCells);""")

# 2) The Honeybear measures block, after the Captain block.
HONEYB = r'''
// THE HONEYBEAR (F-GAME-90 slice 3, EE 1709 design): the glimmer
// redesigned per MONSTER-REDESIGN-UNCANNY §3.2 — Shepard's 1926 bear
// (Winnie-the-Pooh as drawn by E. H. Shepard, public domain 2022):
// round belly, small ears, dot-eyed, unclothed — the absence of the
// famous shirt is itself the first wrong note. The wrongness is
// measured, and the measures live here as named constants + pure
// helpers so the suite can pin them exactly. The kind id stays
// "surface" — its hp, stage ticks/names, action repertoire and
// tables, pack aggro, snare behaviour and phase discipline are
// untouched; this is its body, gait, timing and voice, rebuilt with
// care. Teaching addition (§3.2): not everything slow is safe, and
// not everything familiar is itself.
// --- Proportion: the head is a child's drawing of the bear — 10%
// too LARGE (the roster varies its drift: the Whistler's head is
// +20% relative, the Captain's 8% too small, his 10% too large).
export const HONEYBEAR_HEAD_BASE_D = 0.62; // the proportional head diameter for this body, local units
export const HONEYBEAR_HEAD_SCALE = 1.10; // head 10% too large: the stated drift
export function honeybearHeadD() { return HONEYBEAR_HEAD_BASE_D * HONEYBEAR_HEAD_SCALE; }
export const HONEYBEAR_TOTAL_H = 1.85; // total standing height, local units
// --- The tilt: the head is tilted 6 degrees and the tilt NEVER
// corrects — at every time, in every state, the same 6 degrees.
export const HONEYBEAR_HEAD_TILT_DEG = 6; // degrees, exactly as designed
export function honeybearHeadTiltRad() { return HONEYBEAR_HEAD_TILT_DEG * Math.PI / 180; }
export function honeybearHeadTiltAt(tMs) { return honeybearHeadTiltRad(); } // never corrects: time is not an input to the answer
// --- The walk: one frame short — a visible hitch every FOURTH
// step, built from the walk cycle itself (the hitch step's cycle
// carries one frame fewer), not a stutter effect laid over it. A
// step is HONEYBEAR_STEP_CELLS of distance the body actually
// travelled (honeybearAdvanceSteps is fed _monsterMove's
// post-constraint moved distance), so the hitch scales
// acceleration/presentation ONLY — it never writes a position,
// never changes a desired velocity's direction, and every
// displacement still passes _monsterMove's constraint pass
// (_monsterEnterable: the F-GAME-44 bubble plus _monsterPassable).
// Composition (F-GAME-51): per-step accel composes inside
// _monsterMove's integration, downstream of monsterAccelFor and
// upstream of the desired-velocity ceiling clamp and the
// constraint pass — no movement source in this design displaces
// the body through walls.
export const HONEYBEAR_STEP_CELLS = 0.6; // one step = 0.6 cells of travelled distance
export const HONEYBEAR_HITCH_EVERY = 4; // every fourth step hitches
export function honeybearStepIsHitch(stepIndex) { return (((stepIndex || 0) % HONEYBEAR_HITCH_EVERY) + HONEYBEAR_HITCH_EVERY) % HONEYBEAR_HITCH_EVERY === HONEYBEAR_HITCH_EVERY - 1; } // steps 3, 7, 11, ... are the hitch steps
export function honeybearWalkCycleFrames(stepIndex) { return honeybearStepIsHitch(stepIndex) ? 3 : 4; } // the hitch step's cycle is one frame short
export function honeybearAdvanceSteps(m, movedCells) {
  if (!m || !(movedCells > 0)) return m ? (m._honeybearStep || 0) : 0;
  m._honeybearStepAcc = (m._honeybearStepAcc || 0) + movedCells;
  while (m._honeybearStepAcc >= HONEYBEAR_STEP_CELLS) {
    m._honeybearStepAcc -= HONEYBEAR_STEP_CELLS;
    m._honeybearStep = (m._honeybearStep || 0) + 1;
  }
  return m._honeybearStep || 0;
}
// --- Honey-slow accel, heavy decel: he starts like wading and
// stops like a dropped weight. The accel factor scales the rate
// inside _monsterMove (0.55 plain, 0.30 on the hitch step); the
// decel factor multiplies his own rate at the backward clamp, so
// slowing is DECEL_FACTOR x faster than his own starting — the
// asymmetry is the feel, and both compose inside the shipped
// model: MONSTER_ACCEL.surface stays 1.0 and the ceilings stand.
export const HONEYBEAR_ACCEL_FACTOR = 0.55; // honey-slow: he starts like wading
export const HONEYBEAR_HITCH_ACCEL_FACTOR = 0.30; // the hitch step barely spools
export function honeybearAccelFactor(stepIndex) {
  return honeybearStepIsHitch(stepIndex) ? HONEYBEAR_HITCH_ACCEL_FACTOR : HONEYBEAR_ACCEL_FACTOR;
}
export const HONEYBEAR_DECEL_FACTOR = 2.4; // heavy decel: he stops like a dropped weight
// The Honeybear's own gesture clock: advances while he moves,
// except on a hitch step, when the walk cycle is one frame short
// and the gesture holds for that frame — his own helper; neither
// the Whistler's nor the Captain's clock is reused here.
export function honeybearGesturePhase(phase, moving, dtS, stepIndex) {
  return moving && !honeybearStepIsHitch(stepIndex) ? phase + dtS * 6 : phase;
}
// --- The gaze: when he looks at the fox he looks slightly PAST
// him — a constant offset of ~4 degrees, always.
export const HONEYBEAR_GAZE_OFFSET_DEG = 4; // ~4 degrees past the fox, exactly as designed
export function honeybearGazeOffsetRad() { return HONEYBEAR_GAZE_OFFSET_DEG * Math.PI / 180; }
export function honeybearGazeYaw(heading) { return (heading || 0) + honeybearGazeOffsetRad(); }
// --- The solid head: where the glimmer shimmers, his outline
// shimmers EXCEPT the head — the head stays solid while the body
// goes faint. The shipped phase-visibility stands (this helper
// decides no visibility); it is the presentation split, head vs
// body: any body presence at all carries a fully solid head.
export function honeybearHeadOpacity(bodyOpacity) { return bodyOpacity > 0 ? 1 : 0; }
// --- Breath: it moves the BELLY, not the head — a slow swell the
// view applies to the belly mesh only; the head group is never
// scaled or bobbed by it.
export const HONEYBEAR_BREATH_MS = 3600; // one slow breath
export function honeybearBreathScale(tMs) { return 1 + 0.045 * Math.sin((tMs || 0) * Math.PI * 2 / HONEYBEAR_BREATH_MS); }
// --- Sound: a hum in the bear's register — the right tune family,
// the notes arriving in the right order but with the gaps wrong:
// the rests are where the notes should be, ONCE per phrase. The
// phrase is five slots; exactly one slot (HONEYBEAR_HUM_REST_INDEX)
// is a rest where a note should be, and the remaining notes keep
// their order and pitch.
export const HONEYBEAR_HUM_BASE_HZ = 196; // the bear's register (G3)
export const HONEYBEAR_HUM_SEMITONES = [0, 4, 7, 4, 0]; // the phrase's notes, in order
export const HONEYBEAR_HUM_REST_INDEX = 2; // the third slot rests where a note should be
export const HONEYBEAR_HUM_NOTE_MS = 340;
export const HONEYBEAR_HUM_GAIN = 0.12;
export function honeybearHumPhrase() {
  return HONEYBEAR_HUM_SEMITONES.map((semi, i) => i === HONEYBEAR_HUM_REST_INDEX ? null : semi);
}
export function honeybearHumNoteHz(slotIndex) {
  const phrase = honeybearHumPhrase();
  if (slotIndex < 0 || slotIndex >= phrase.length || phrase[slotIndex] === null) return null;
  return HONEYBEAR_HUM_BASE_HZ * Math.pow(2, phrase[slotIndex] / 12);
}

'''
rep("""
// THE BRACEHOLD: its own pace""", HONEYB + """
// THE BRACEHOLD: its own pace""")

p.write_text(s, encoding="utf-8")
print("world.js edited ok")
