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
// FIX-ANIM (EE 5330; Will, 2026-12-16, playtest of EE 5114: "enemies aren't animated - we need keyframe/kinematics", F-GAME-148): THE ROSTER ROLL-OUT.
// Every kind buildMonsterMesh renders gets keyed cycles in the withe's form and under the one law: a locomotion loop (four named beats: two
// plants, two pushes — a trot; swing is the leg/appendage stride, each diagonal leg pair opposite), an additive action one-shot started by the
// kind's attack event (wind / strike / recover -> exactly zero at the end), and a sleep loop for every kind that sleeps (nocturnalStateFor .resting:
// the withe and the pillar). Two builders keep the authoring idiom (named keys, pose parameters at named beats) without retyping the mirror beats:
// kfLoop4 mirrors the stride (beats 3-4 are beats 1-2 with the swing reversed); kfShot is the withe's action shape (rest -> wind 0.3 -> strike 0.5
// -> recover 0.75 -> rest at 1). Amplitudes and periods per kind are DERIVED (DIAGNOSIS-FIX-ANIM-ee5330.md §3) from each kind's shipped
// character (body scale, accel, epithet); every cycle is measured against KF_STILLNESS_BOUND_MS by PIN-ANIM-2.
const kfMirror = (p) => ({ ...p, swing: -p.swing });
export function kfLoop4(periodMs, names, plant, push) {
  return { kind: "loop", periodMs, keys: [
    { name: names[0], t: 0.0, pose: plant }, { name: names[1], t: 0.25, pose: push },
    { name: names[2], t: 0.5, pose: kfMirror(plant) }, { name: names[3], t: 0.75, pose: kfMirror(push) },
  ] };
}
export function kfShot(periodMs, names, wind, strike, recover) {
  return { kind: "oneshot", additive: true, periodMs, keys: [
    { name: "rest", t: 0.0, pose: P(0, 0, 0, 0) }, { name: names[0], t: 0.3, pose: wind },
    { name: names[1], t: 0.5, pose: strike }, { name: names[2], t: 0.75, pose: recover },
  ] };
}
const KF_STRIDE = ["plant", "push", "plant2", "push2"];
const KF_ROSTER = {
  // THE HONEYBEAR (surface): a slow familiar amble; the lunge rears and drops.
  surface: { locomotion: kfLoop4(1150, ["amble", "lift", "amble2", "lift2"], P(0.95, 0.08, 0.0, -0.3), P(1.05, 0.02, 0.06, 0.0)),
    action: kfShot(700, ["rear", "lunge", "settle"], P(0.10, -0.20, 0.08, 0.3), P(-0.10, 0.30, -0.04, -0.5), P(0.03, 0.05, 0.02, 0.1)) },
  // THE HUSK: heavy, banked heat — a deep stomp; the spit heaves up from the belly.
  husk: { locomotion: kfLoop4(1100, ["stomp", "heave", "stomp2", "heave2"], P(0.93, 0.12, 0.0, -0.35), P(1.05, 0.03, 0.06, 0.0)),
    action: kfShot(760, ["heave", "spit", "slump"], P(0.12, -0.25, 0.08, 0.4), P(-0.14, 0.32, -0.05, -0.6), P(0.03, 0.06, 0.02, 0.15)) },
  // THE WHISTLER (flicker): a narrow, loping prowl — body only; syncWhistler keeps his own legs, tail and grin.
  flicker: { locomotion: kfLoop4(800, ["lope", "rise", "lope2", "rise2"], P(0.97, 0.06, 0.0, -0.3), P(1.03, 0.0, 0.04, 0.0)),
    action: kfShot(600, ["coil", "dart", "unwind"], P(0.06, -0.15, 0.05, 0.3), P(-0.08, 0.28, -0.03, -0.5), P(0.02, 0.04, 0.01, 0.1)) },
  // THE BRACEHOLD: rooted — a wide low sway; its strike is a crouch then a shove.
  bracehold: { locomotion: kfLoop4(1000, ["brace", "shift", "brace2", "shift2"], P(0.94, 0.08, 0.0, -0.3), P(1.04, 0.0, 0.05, 0.0)),
    action: kfShot(720, ["crouch", "shove", "reset"], P(-0.12, -0.15, -0.06, 0.3), P(0.08, 0.35, 0.06, -0.5), P(0.02, 0.05, 0.01, 0.1)) },
  // THE UNDERCUT: skims low and fast, leaned into the cut.
  undercut: { locomotion: kfLoop4(720, ["skim", "carve", "skim2", "carve2"], P(0.95, 0.18, 0.0, -0.45), P(1.04, 0.08, 0.05, 0.0)),
    action: kfShot(600, ["draw", "cut", "follow"], P(-0.08, -0.10, 0.05, 0.4), P(-0.10, 0.40, -0.08, -0.6), P(0.02, 0.08, 0.01, 0.15)) },
  // THE STRATUM: layers grinding over one another — a shear, little lift.
  stratum: { locomotion: kfLoop4(960, ["settle", "shear", "settle2", "shear2"], P(0.94, 0.06, 0.0, -0.3), P(1.05, 0.0, 0.04, 0.0)),
    action: kfShot(800, ["fault", "slip", "lock"], P(0.10, -0.18, 0.06, 0.3), P(-0.12, 0.30, -0.05, -0.5), P(0.03, 0.05, 0.02, 0.1)) },
  // THE THICKET: a canopy that walks — rustle and sway.
  thicket: { locomotion: kfLoop4(1180, ["rustle", "sway", "rustle2", "sway2"], P(0.96, 0.08, 0.0, -0.4), P(1.05, 0.02, 0.06, 0.0)),
    action: kfShot(760, ["gather", "lash", "rest-in"], P(0.08, -0.20, 0.06, 0.4), P(-0.10, 0.30, -0.04, -0.6), P(0.02, 0.05, 0.02, 0.15)) },
  // THE BLOOM: petals open and close as it goes.
  bloom: { locomotion: kfLoop4(1300, ["close", "open", "close2", "open2"], P(0.92, 0.05, 0.0, -0.3), P(1.08, -0.02, 0.07, 0.0)),
    action: kfShot(700, ["swell", "burst", "fold"], P(0.14, -0.15, 0.08, 0.3), P(-0.14, 0.25, -0.05, -0.5), P(0.04, 0.04, 0.02, 0.1)) },
  // THE REACH: long flat strides, leaned out.
  reach: { locomotion: kfLoop4(880, KF_STRIDE, P(0.95, 0.14, 0.0, -0.5), P(1.05, 0.04, 0.08, 0.0)),
    action: kfShot(640, ["extend", "cross", "return"], P(0.06, -0.20, 0.06, 0.4), P(-0.10, 0.38, -0.06, -0.7), P(0.02, 0.06, 0.02, 0.15)) },
  // THE PALE: dust drifting — a light, uneven step.
  pale: { locomotion: kfLoop4(1040, ["drift", "lift", "drift2", "lift2"], P(0.95, 0.07, 0.0, -0.3), P(1.04, 0.01, 0.06, 0.0)),
    action: kfShot(700, ["gather", "spit", "scatter"], P(0.08, -0.18, 0.06, 0.3), P(-0.10, 0.28, -0.04, -0.5), P(0.02, 0.05, 0.02, 0.1)) },
  // THE LONG-EARS (pillar): the stillest body on the roster, never still — a slow post-to-post shift; syncLongEars keeps the ears and lids.
  pillar: { locomotion: kfLoop4(1400, ["post", "shift", "post2", "shift2"], P(0.97, 0.04, 0.0, -0.2), P(1.03, 0.0, 0.03, 0.0)),
    action: kfShot(760, ["rise", "strike", "settle"], P(0.06, -0.15, 0.05, 0.2), P(-0.08, 0.25, -0.04, -0.4), P(0.02, 0.04, 0.01, 0.1)),
    // asleep by day: breath stays sleepRenderTerms' (scaleY keyed at 1 — no double breath); the keyed rest is lean, settle and a leg drift, in quadrature
    sleep: { kind: "loop", periodMs: 4800, keys: [
      { name: "settle", t: 0.0, pose: P(1.0, 0.06, -0.05, 0.0) },
      { name: "drift-in", t: 0.25, pose: P(1.0, 0.0, 0.0, 0.2) },
      { name: "lift", t: 0.5, pose: P(1.0, -0.06, 0.05, 0.0) },
      { name: "drift-out", t: 0.75, pose: P(1.0, 0.0, 0.0, -0.2) },
    ] } },
  // THE PRINCE (mesa): a stately, deliberate pace; syncPrince keeps the head.
  mesa: { locomotion: kfLoop4(1200, ["pace", "carry", "pace2", "carry2"], P(0.96, 0.05, 0.0, -0.3), P(1.04, 0.0, 0.05, 0.0)),
    action: kfShot(760, ["draw", "strike", "compose"], P(0.06, -0.18, 0.05, 0.3), P(-0.10, 0.28, -0.04, -0.5), P(0.02, 0.04, 0.01, 0.1)) },
  // THE MOSS: creeps — a slow ooze, low and wide.
  moss: { locomotion: kfLoop4(1500, ["spread", "creep", "spread2", "creep2"], P(0.90, 0.05, 0.0, -0.25), P(1.06, 0.0, 0.03, 0.0)),
    action: kfShot(820, ["swell", "smother", "ebb"], P(0.12, -0.12, 0.05, 0.25), P(-0.14, 0.25, -0.04, -0.45), P(0.03, 0.04, 0.01, 0.1)) },
  // THE BOUNCER: the bounce is syncBouncer's (bob keyed 0 everywhere — never a doubled arc); the keyed part is squash, lean and the legs.
  bouncer: { locomotion: kfLoop4(940, ["squash", "spring", "squash2", "spring2"], P(0.92, 0.08, 0.0, -0.45), P(1.06, 0.02, 0.0, 0.0)),
    action: kfShot(600, ["coil", "launch", "land"], P(-0.12, -0.12, 0.0, 0.4), P(0.12, 0.30, 0.0, -0.6), P(-0.04, 0.05, 0.0, 0.15)) },
  // THE SMALL ONE: a quick scurry; syncSmallOne keeps the startle.
  smallone: { locomotion: kfLoop4(520, ["scurry", "hop", "scurry2", "hop2"], P(0.94, 0.12, 0.0, -0.5), P(1.05, 0.04, 0.04, 0.0)),
    action: kfShot(480, ["tuck", "nip", "scamper"], P(-0.08, -0.12, -0.03, 0.4), P(0.06, 0.30, 0.04, -0.6), P(0.02, 0.05, 0.01, 0.15)) },
  // THE CAPTAIN (guardian): a heavy rolling gait (the peg); syncCaptain keeps his legs, head and grip. The shadow-spit rocks the bulk.
  guardian: { locomotion: kfLoop4(1400, ["roll", "peg", "roll2", "peg2"], P(0.96, 0.06, 0.0, -0.3), P(1.04, 0.01, 0.05, 0.0)),
    action: kfShot(900, ["draw", "spit", "rock"], P(0.08, -0.18, 0.06, 0.3), P(-0.10, 0.25, -0.04, -0.5), P(0.03, 0.05, 0.02, 0.1)) },
  // THE TRAINING WISP: never attacks (MONSTER_ACTIONS.wisp is empty) — a hover breath over its shipped bob.
  wisp: { locomotion: kfLoop4(2400, ["hover", "rise", "hover2", "rise2"], P(0.96, 0.04, 0.0, -0.2), P(1.04, -0.04, 0.06, 0.0)) },
};
Object.assign(KF_CYCLES, KF_ROSTER);
// Which cycles each kind has: every rendered kind (FIX-ANIM); null for a kind the builder does not render.
export function kfCyclesFor(kind) { return KF_CYCLES[kind] || null; }
// The roster's appendage law for the shared brick legs (buildMonsterMesh's four legs, in its [-,-] [+,-] [-,+] [+,+] order): a trot —
// each diagonal pair (0 & 3, 1 & 2) swings opposite the other. The pose's swing is the stride.
export const KF_LEG_SIGN = [1, -1, -1, 1];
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
