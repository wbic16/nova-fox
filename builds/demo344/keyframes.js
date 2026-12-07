// keyframes.js — KEYFRAMED ENEMY ANIMATION (EE 3052; Will, 2026-12-06: "enemies should use keyframe animation to appear more life-like").
// A cycle is DATA (named keyframes: pose parameters at named beats) plus ONE interpolation law, per kind per state.
// Pure: no DOM, no THREE, no state, no clock — a function of cycle phase only (the L6 discipline), so every viewer sees the same pose at the same phase.
// DESIGN-KEYFRAME-ANIM-ee3052.md names every DERIVED number below.
// Grok 1c's state verbs (SHRINK/FILL/NOTCH/TURN/SPLIT) stay the vocabulary of what a pose change MEANS; keyframes are how poses are sequenced in time.

// THE STILLNESS BOUND (Will, 2026-12-06: "stillness is exiled in all reference frames - stillness is death").
export const KF_STILLNESS_BOUND_MS = 400; // DERIVED: no pose in any cycle holds unchanged beyond this
export const KF_MOTION_EPS = 0.03; // DERIVED: "unchanged" = no parameter moved by >= this fraction of its own declared scale inside any bound-window
// The scale of each pose parameter (what a "full" change of it is). Poses are plain objects over these names.
export const KF_PARAM_SCALE = { scaleY: 0.1, leanFwd: 0.1, bob: 0.1, swing: 0.5 }; // DERIVED
export const KF_PARAMS = Object.keys(KF_PARAM_SCALE);

// THE ONE INTERPOLATION LAW — "KF-COS": between adjacent keyframes at t0 < t1, with u = (phase - t0)/(t1 - t0), the pose is a + (b - a)*(1 - cos(pi*u))/2, per parameter. The cycle is closed (the last key wraps to the first at t = 1). Pure.
export const KF_LAW = "KF-COS";
export function kfEase(u) { return (1 - Math.cos(Math.PI * u)) / 2; }
export function kfWrapPhase(p) { return p - Math.floor(p); }
export function kfSample(cycle, phase) {
  const keys = cycle.keys, p = kfWrapPhase(phase);
  let i = keys.length - 1; // the last key's segment wraps to keys[0] at t = 1
  for (let k = 0; k < keys.length; k++) { if (keys[k].t > p) { i = k - 1; break; } }
  if (i < 0) i = keys.length - 1;
  const a = keys[i], b = keys[(i + 1) % keys.length];
  const t0 = a.t, t1 = i === keys.length - 1 ? 1 + b.t : b.t;
  const pp = p < t0 ? p + 1 : p;
  const e = kfEase(t1 === t0 ? 0 : (pp - t0) / (t1 - t0));
  const out = {};
  for (const n of KF_PARAMS) out[n] = a.pose[n] + (b.pose[n] - a.pose[n]) * e;
  return out;
}
// A cycle's phase at a time: the cycle's own period plus a per-creature offset (never in unison). Pure.
export function kfPhaseAt(cycle, nowMs, offsetMs) { return kfWrapPhase(((nowMs || 0) + (offsetMs || 0)) / cycle.periodMs); }
// A one-shot cycle's phase since its start: null before start or at/after its end.
export function kfOneShotPhase(cycle, ageMs) { return ageMs >= 0 && ageMs < cycle.periodMs ? ageMs / cycle.periodMs : null; }

const P = (scaleY, leanFwd, bob, swing) => ({ scaleY, leanFwd, bob, swing });
// THE WITHE (the build kind). Three states: locomotion (it hangs in the strands and "comes down them fast"), action (its spit), sleep (by day, nocturnalStateFor .resting).
// scaleY: multiplier on the body's y (1 = shipped size) · leanFwd: forward lean, rad (the mesh front is +x) · bob: mesh y offset · swing: the strands' sway, rad (each strand lags by its index).
export const KF_CYCLES = {
  withe: {
    locomotion: { kind: "loop", periodMs: 840, keys: [ // two stride beats per cycle; the strands sweep once
      { name: "gather", t: 0.0, pose: P(0.95, 0.10, 0.0, -0.25) },
      { name: "reach", t: 0.25, pose: P(1.06, 0.02, 0.09, 0.0) },
      { name: "gather2", t: 0.5, pose: P(0.95, 0.10, 0.0, 0.25) },
      { name: "reach2", t: 0.75, pose: P(1.06, 0.02, 0.09, 0.0) },
    ] },
    action: { kind: "oneshot", additive: true, periodMs: 700, keys: [ // the spit: draw up, whip forward, recover — ADDED to the locomotion pose, which keeps playing underneath (so no frame ever freezes)
      { name: "rest", t: 0.0, pose: P(0, 0, 0, 0) },
      { name: "windup", t: 0.3, pose: P(0.10, -0.22, 0.10, 0.5) },
      { name: "spit", t: 0.5, pose: P(-0.12, 0.30, -0.04, -0.7) },
      { name: "recover", t: 0.75, pose: P(0.03, 0.05, 0.02, 0.15) },
    ] }, // the last key (t 0.75) wraps to "rest" at t = 1: the overlay returns to exactly zero
    sleep: { kind: "loop", periodMs: 5200, keys: [ // breath and sway in quadrature: while the breath turns, the strands are mid-sweep
      { name: "exhale", t: 0.0, pose: P(0.93, 0.02, -0.03, 0.0) },
      { name: "drift-in", t: 0.25, pose: P(1.0, 0.0, 0.0, 0.06) },
      { name: "inhale", t: 0.5, pose: P(1.07, -0.02, 0.02, 0.0) },
      { name: "drift-out", t: 0.75, pose: P(1.0, 0.0, 0.0, -0.06) },
    ] },
  },
};
// Which cycles each kind has (the design lists them; the rest of the roster is follow-on work, NOT this item).
export function kfCyclesFor(kind) { return KF_CYCLES[kind] || null; }
// The pose a kind wears at a moment: the state picks the loop; an action overlay (if any) is ADDED. state: "locomotion" | "sleep".
export function kfPoseFor(kind, state, nowMs, offsetMs, actionAgeMs) {
  const set = kfCyclesFor(kind); if (!set || !set[state]) return null;
  const c = set[state];
  const pose = kfSample(c, kfPhaseAt(c, nowMs, offsetMs));
  const a = set.action;
  if (state !== "sleep" && a && actionAgeMs !== undefined && actionAgeMs !== null) {
    const ph = kfOneShotPhase(a, actionAgeMs);
    if (ph !== null) { const d = kfSample(a, ph); for (const n of KF_PARAMS) pose[n] += d[n]; }
  }
  return pose;
}
