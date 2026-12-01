#!/usr/bin/env python3
"""EE 1690 BUILD — The Captain (F-GAME-90 slice 2): world.js edits.
Anchored exact replacements; every anchor must occur exactly once."""
from pathlib import Path
p = Path("builds/demo159/world.js")
s = p.read_text(encoding="utf-8")

def rep(old, new, label):
    global s
    n = s.count(old)
    assert n == 1, f"{label}: anchor count {n}"
    s = s.replace(old, new)
    print(f"ok: {label}")

# 1. monsterAccelFor — the limp composes INSIDE the accel rate.
rep(
"""  return (MONSTER_ACCEL[m.kind] ?? 1.0) * (1 + AGGRESSION_ACCEL_PER_HIT * aggressionLevel(m));
}""",
"""  // THE CAPTAIN (F-GAME-90 slice 2): the guardian's rate also carries
  // the limp — captainAccelFactor (defined with the Captain measures
  // below; function declarations hoist, its constants are read at
  // call time) scales the rate per stride: 100% on the whole-leg
  // stride, 62% on the peg stride. It only ever LOWERS the rate, so
  // the aggression factor and the EE 1427/1429 ceilings stand.
  return (MONSTER_ACCEL[m.kind] ?? 1.0) * (1 + AGGRESSION_ACCEL_PER_HIT * aggressionLevel(m))
    * (m && m.kind === "guardian" ? captainAccelFactor(m._captainStride || 0) : 1);
}""", "monsterAccelFor limp factor")

# 2. _monsterMove — stride advances by distance actually moved, AFTER
# the constraint pass has settled the position.
rep(
"""    return { blocked, moved: Math.hypot(m.px - oldPx, m.py - oldPy) };
  }""",
"""    const movedCells = Math.hypot(m.px - oldPx, m.py - oldPy);
    // THE CAPTAIN: the stride ledger advances by the distance the
    // constraint pass actually let the body travel — a stride the
    // wall refused is not a stride taken, so the limp can never
    // change WHICH cells are enterable, only how fast the body
    // accelerates toward them (see the Captain block below).
    if (m.kind === "guardian") captainAdvanceStride(m, movedCells);
    return { blocked, moved: movedCells };
  }""", "_monsterMove stride advance")

# 3. The Captain measures block, after the Whistler's whistle helpers.
rep(
"""export function whistleGainAt(distanceCells) { return WHISTLE_GAIN; }
""",
"""export function whistleGainAt(distanceCells) { return WHISTLE_GAIN; }

// THE CAPTAIN (F-GAME-90 slice 2, EE 1689 design): the guardian
// redesigned per MONSTER-REDESIGN-UNCANNY §3.3 — Pete as depicted in
// the 1928 cartoons (Steamboat Willie iteration, public domain 2024):
// bulk, belly, peg leg, captain's posture, at guardian scale in the
// Unexpected Hall. The wrongness is measured, and the measures live
// here as named constants + pure helpers so the suite can pin them
// exactly. The kind id stays "guardian" — its phases (exact-thirds,
// F-GAME-61), bared Heart and its gate, slam with its shipped Y-gate,
// shadow-spit / roar repertoire, hp and fight tables are untouched;
// this is its body, gait, timing and voice, rebuilt with care.
// Teaching addition (§3.3): authority kept too long in the dark.
// --- Proportion: the head is 8% too SMALL for the bulk (the inverse
// of the Whistler's drift — the roster varies its direction).
export const CAPTAIN_HEAD_BASE_D = 0.68; // the proportional head diameter for this bulk, local units
export const CAPTAIN_HEAD_SCALE = 0.92; // head 8% too small: the stated drift
export function captainHeadD() { return CAPTAIN_HEAD_BASE_D * CAPTAIN_HEAD_SCALE; }
export const CAPTAIN_TOTAL_H = 1.9; // total standing height, local units (before the shipped 1.7 guardian scale)
// --- The limp: the peg leg is on the WRONG side from the 1928 frames
// (the mesh carries it on the side the frames do not), and the gait
// asymmetry is built into the accel model: accel on the whole-leg
// stride 100%, on the peg stride 62%. A stride is CAPTAIN_STRIDE_CELLS
// of distance the body actually travelled (captainAdvanceStride is
// fed _monsterMove's post-constraint moved distance), so the limp
// scales acceleration ONLY — it never writes a position, never
// changes a desired velocity's direction, and every displacement
// still passes _monsterMove's constraint pass (_monsterEnterable:
// the F-GAME-44 bubble plus _monsterPassable's guardian Hall bounds).
// Composition (F-GAME-114): per-stride accel composes multiplicatively
// inside monsterAccelFor, upstream of the desired-velocity ceiling
// clamp and the constraint pass — no movement source in this design
// displaces the body through walls.
export const CAPTAIN_STRIDE_CELLS = 1.0; // one stride = one cell of travelled distance
export const CAPTAIN_LIMP_WHOLE_FACTOR = 1.0; // accel on the whole-leg stride: 100%
export const CAPTAIN_LIMP_PEG_FACTOR = 0.62; // accel on the peg stride: 62%
export function captainStrideIsPeg(strideIndex) { return ((strideIndex || 0) % 2) === 1; } // strides alternate; the odd strides are the peg's
export function captainAccelFactor(strideIndex) {
  return captainStrideIsPeg(strideIndex) ? CAPTAIN_LIMP_PEG_FACTOR : CAPTAIN_LIMP_WHOLE_FACTOR;
}
export function captainAdvanceStride(m, movedCells) {
  if (!m || !(movedCells > 0)) return m ? (m._captainStride || 0) : 0;
  m._captainStrideAcc = (m._captainStrideAcc || 0) + movedCells;
  while (m._captainStrideAcc >= CAPTAIN_STRIDE_CELLS) {
    m._captainStrideAcc -= CAPTAIN_STRIDE_CELLS;
    m._captainStride = (m._captainStride || 0) + 1;
  }
  return m._captainStride || 0;
}
// --- He NEVER blinks (the roster's blink rule: only the Captain
// never blinks; the others blink wrong). No blink state exists for
// him at all — this helper is the pin: at every time, both eyes open.
export function captainBlinkState(tMs) { return { leftClosed: false, rightClosed: false }; }
// --- Head lag: the head is a half-second behind the body in every
// turn, then arrives ALL AT ONCE. While the body is turning, the
// head wears the heading from CAPTAIN_HEAD_LAG_MS ago; the moment
// the body stops turning, the head snaps to the body's heading.
export const CAPTAIN_HEAD_LAG_MS = 500; // a half-second, exactly as designed
export function captainHeadYaw(bodyYaw, laggedYaw, bodyTurning) {
  return bodyTurning ? laggedYaw : bodyYaw;
}
// --- The still phase: between phases he stands still a full 3 s,
// breathing audibly, doing nothing — while the grip closes on
// nothing, slowly. The clock is pure; the view (syncCaptain) starts
// it at each phase change (guardianPhase) and wears it.
export const CAPTAIN_STILL_MS = 3000; // a full 3 s, exactly as designed
export function captainStillActive(msSincePhaseChange) {
  return msSincePhaseChange !== null && msSincePhaseChange !== undefined
    && msSincePhaseChange >= 0 && msSincePhaseChange < CAPTAIN_STILL_MS;
}
export function captainGripClose(msSincePhaseChange) {
  if (msSincePhaseChange === null || msSincePhaseChange === undefined || msSincePhaseChange <= 0) return 0;
  return Math.min(1, msSincePhaseChange / CAPTAIN_STILL_MS); // fully closed exactly as the still phase ends
}
// --- The face does not change at all when the Heart bares: one face
// descriptor for every heart state — no blink, no expression shift.
export function captainFaceFor(heartBared) {
  return { blink: false, expression: "unchanged", eyesTrackFox: true };
}
// --- The mouth opens ONLY for the roar: a pure window after a roar.
export const CAPTAIN_MOUTH_OPEN_MS = 700; // the roar's open window
export function captainMouthOpen(msSinceRoar) {
  if (msSinceRoar === null || msSinceRoar === undefined || msSinceRoar < 0) return 0;
  if (msSinceRoar >= CAPTAIN_MOUTH_OPEN_MS) return 0;
  return msSinceRoar < 120 ? msSinceRoar / 120 : 1; // opens over 120 ms, held, then shut
}
// --- Sound: no whistle — a low note, held, from nowhere in
// particular, a fifth BELOW the Whistler's first note. The Whistler's
// first note is whistleNoteHz(0) = WHISTLE_BASE_HZ (784 Hz); a
// perfect fifth below is -7 semitones: 784 x 2^(-7/12) = 523.25 Hz.
export const CAPTAIN_NOTE_INTERVAL_SEMITONES = -7; // a perfect fifth below
export const CAPTAIN_NOTE_HOLD_MS = 2600; // held, not phrased
export const CAPTAIN_NOTE_GAIN = 0.1;
export function captainNoteHz() { return whistleNoteHz(0) * Math.pow(2, CAPTAIN_NOTE_INTERVAL_SEMITONES / 12); }
// His peg strikes the floor a SIXTEENTH late against his step cycle.
export const CAPTAIN_STEP_CYCLE_MS = 1300; // two world ticks (650 ms) per full step cycle
export const CAPTAIN_PEG_LATE_FRACTION = 1 / 16; // a sixteenth late, exactly as designed
export function captainPegStrikeDelayMs(stepCycleMs) { return stepCycleMs * CAPTAIN_PEG_LATE_FRACTION; }
// The roar is pitched a quarter-tone under the Hall's own resonance.
// The Hall's resonance is a named design constant of this build (the
// low mode of the Hall's volume); a quarter-tone is -50 cents — the
// Captain's OWN constant, not the Whistler's flat-fifth constant.
export const CAPTAIN_HALL_RESONANCE_HZ = 98; // the Hall's own low resonance, Hz
export const CAPTAIN_ROAR_CENTS = -50; // a quarter-tone under
export function captainRoarHz() { return CAPTAIN_HALL_RESONANCE_HZ * Math.pow(2, CAPTAIN_ROAR_CENTS / 1200); }
""", "Captain measures block")

p.write_text(s, encoding="utf-8")
print("world.js written", len(s))
