#!/usr/bin/env python3
"""F-GAME-90 slice 1 (EE 1589): the Whistler — flicker redesign.
Applied to builds/demo119 only. Every replacement is count-asserted."""
import sys
from pathlib import Path

D = Path(sys.argv[1] if len(sys.argv) > 1 else "builds/demo119")

def patch(path, pairs):
    src = path.read_text(encoding="utf-8")
    for old, new, n in pairs:
        c = src.count(old)
        assert c == n, f"{path.name}: anchor count {c} != {n} for: {old[:80]!r}"
        src = src.replace(old, new)
    path.write_text(src, encoding="utf-8")
    print(f"patched {path.name}: {len(pairs)} edits")

# ---------------------------------------------------------------- world.js
WORLD_ADD = '''
// THE WHISTLER (F-GAME-90 slice 1, EE 1589): the flicker redesigned
// per MONSTER-REDESIGN-UNCANNY §3.1 — the 1928 mouse (Steamboat Willie
// iteration, public domain 2024): round ears, long thin tail, button
// shorts, oversized shoes, BARE knuckled hands, subspace monochrome.
// The wrongness is measured, and the measures live here as named
// constants + pure helpers so the suite can pin them exactly. The
// kind id stays "flicker" — its phase behaviour, fight tables, accel
// entry (2.0) and F-GAME-44 gates are untouched; this is its body,
// face, timing and voice, rebuilt with care.
export const WHISTLER_HEAD_D = 0.704; // head diameter, local units
export const WHISTLER_TOTAL_H = 1.549; // total standing height, local units
export const WHISTLER_HEAD_TO_BODY_RATIO = 2.2; // head : total = 1 : 2.2 (the model's sheet reads ~1:3)
export const WHISTLER_ARM_BASE = 0.7; // the proportional arm for this body, local units
export const WHISTLER_ARM_FACTOR = 1.12; // arms +12% long — the hands reach the knees
export function whistlerArmLength() { return WHISTLER_ARM_BASE * WHISTLER_ARM_FACTOR; }
export const WHISTLER_TAIL_BASE = 0.951; // the proportional tail for this body, local units
export const WHISTLER_TAIL_FACTOR = 1.3; // tail +30% long
export const WHISTLER_TAIL_SEGMENTS = 6; // the tail is its own articulated chain, not a line
export const WHISTLER_TAIL_LAG_MS = 400; // it moves against his turn — ~0.4 s of lag
export function whistlerTailLength() { return WHISTLER_TAIL_BASE * WHISTLER_TAIL_FACTOR; }
// The split blink: left eye, then the right 180–260 ms later, NEVER
// together; while he is out of phase the eyes stay open, unblinking.
export const WHISTLER_BLINK_CYCLE_MS = 3600;
export const WHISTLER_BLINK_CLOSE_MS = 140;
export const WHISTLER_BLINK_OFFSET_MS = 220; // inside the designed 180–260 ms band
export function whistlerBlinkState(tMs, outOfPhase) {
  if (outOfPhase) return { leftClosed: false, rightClosed: false };
  const t = ((tMs % WHISTLER_BLINK_CYCLE_MS) + WHISTLER_BLINK_CYCLE_MS) % WHISTLER_BLINK_CYCLE_MS;
  return {
    leftClosed: t < WHISTLER_BLINK_CLOSE_MS,
    rightClosed: t >= WHISTLER_BLINK_OFFSET_MS && t < WHISTLER_BLINK_OFFSET_MS + WHISTLER_BLINK_CLOSE_MS,
  };
}
// The grin: the 1928 grin widened 15%, held 2.5 s past disengage.
export const WHISTLER_GRIN_BASE_W = 0.3;
export const WHISTLER_GRIN_FACTOR = 1.15;
export const WHISTLER_GRIN_HOLD_MS = 2500;
export function whistlerGrinWidth() { return WHISTLER_GRIN_BASE_W * WHISTLER_GRIN_FACTOR; }
export function whistlerGrinActive(engaged, msSinceDisengage) {
  if (engaged) return true;
  return msSinceDisengage !== null && msSinceDisengage !== undefined && msSinceDisengage <= WHISTLER_GRIN_HOLD_MS;
}
// Idle: absolute stillness (no breath) up to 4 s. The shipped stop is
// FLICKER_STOP_TICKS x 650 ms = 3.9 s — inside this cap by design.
export const WHISTLER_IDLE_STILL_MAX_MS = 4000;
// Re-entry: he materializes mid-stride, with ONE frame of slide before
// the accel curve catches him (the shipped accel model is unchanged).
export const WHISTLER_REENTRY_SLIDE_FRAMES = 1;
export const WHISTLER_REENTRY_SLIDE_CELLS = 0.3;
// The gesture clock: advances only while he moves, frozen whole in
// the stillness — so he resumes MID-gesture, never from a reset pose.
export function whistlerGesturePhase(phase, moving, dtS) {
  return moving ? phase + dtS * 7 : phase;
}
// The whistle: four notes of a familiar-feeling tune in tempo, the
// fifth a quarter-tone flat (-50 cents), then silence one beat too
// long (two beats where one is expected). Its volume does NOT fall
// off with distance the way other sounds do — whistleGainAt is a
// constant, and that constancy is the design.
export const WHISTLE_BASE_HZ = 784;
export const WHISTLE_SEMITONES = [0, 2, 4, 7, 9];
export const WHISTLE_FLAT_CENTS = -50;
export const WHISTLE_NOTE_MS = 240;
export const WHISTLE_TRAILING_SILENCE_MS = 480;
export const WHISTLE_GAIN = 0.16;
export function whistleNoteHz(i) {
  const semi = WHISTLE_SEMITONES[i] + (i === WHISTLE_SEMITONES.length - 1 ? WHISTLE_FLAT_CENTS / 100 : 0);
  return WHISTLE_BASE_HZ * Math.pow(2, semi / 12);
}
export function whistleGainAt(distanceCells) { return WHISTLE_GAIN; }
'''

patch(D / "world.js", [(
    '''export function flickerRises(seed, sx, sy) {
  return kernels.hash(`${seed}|flicker|${sx},${sy}`) % 5 === 0;
}
''',
    '''export function flickerRises(seed, sx, sy) {
  return kernels.hash(`${seed}|flicker|${sx},${sy}`) % 5 === 0;
}
''' + WORLD_ADD,
    1,
)])

# ---------------------------------------------------------------- game3.js
OLD_FLICKER_BRANCH = '''  if (kind === "flicker") {
    // THE FLICKER: a glimmer that never learned to stay — the dark
    // body stretched long, pale silver-white studs, flare eyes above.
    // Its light is a brief strobe at each stop (syncMonsterMeshes),
    // dark while it runs: NO steady PointLight here.
    g.scale.setScalar(0.8);
    dark.color.set(0x0a1230);
    studMat.color.set(0xdfe8ee); studMat.emissive.set(0xcfe8ff); studMat.emissiveIntensity = 1.4;
    body.scale.set(1.5, 1.0, 0.9); // elongated bricks
    body.position.y = 0.95;
  }
'''

NEW_FLICKER_BRANCH = '''  if (kind === "flicker") {
    // THE WHISTLER (F-GAME-90 slice 1, EE 1589): the flicker rebuilt
    // whole as the 1928 mouse of MONSTER-REDESIGN-UNCANNY §3.1 —
    // round ears on a round head (head : total = 1 : 2.2), button
    // shorts, oversized shoes, BARE knuckled hands (four fingers,
    // each jointed), teeth in the grin, one eye-shine point per eye,
    // and a long thin tail built as its own articulated chain.
    // Subspace monochrome — the 1928 black-and-white is his original
    // palette. The shared brick parts are cleared; this kind is
    // built from its own parts, below. Its light is a brief strobe
    // at each stop (syncMonsterMeshes), dark while it runs:
    // NO steady PointLight here.
    g.clear();
    const mono = mat(0x0c0c0e, 0x05050a, 0.35);
    const monoSoft = mat(0x1c1c20, 0x0a0a10, 0.3);
    const pale = mat(0xd9d9d9, 0x555555, 0.5);
    const skin = mat(0x8f8f8f, 0x222222, 0.35); // bare hands: grey, gloveless, his own skin in monochrome
    const HD = WHISTLER_HEAD_D;
    // Oversized shoes on pivoted leg groups (the stride lives in
    // the pivot, frozen whole during the stillness).
    const whistlerLegs = [];
    for (const s of [-1, 1]) {
      const legG = new THREE.Group();
      legG.position.set(0, 0.36, s * 0.16);
      const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.045, 0.05, 0.3, 8), mono);
      leg.position.y = -0.13;
      legG.add(leg);
      const shoe = new THREE.Mesh(new THREE.SphereGeometry(0.21, 12, 10), monoSoft);
      shoe.scale.set(1.45, 0.55, 0.85); // oversized: a full head-width long
      shoe.position.set(0.1, -0.27, 0);
      legG.add(shoe);
      g.add(legG);
      whistlerLegs.push(legG);
    }
    // Button shorts: dark, with the two white buttons of 1928.
    const shorts = new THREE.Mesh(new THREE.BoxGeometry(0.52, 0.3, 0.58), monoSoft);
    shorts.position.set(0, 0.52, 0);
    g.add(shorts);
    for (const s of [-1, 1]) {
      const btn = new THREE.Mesh(new THREE.CylinderGeometry(0.05, 0.05, 0.03, 10), pale);
      btn.rotation.z = Math.PI / 2;
      btn.position.set(0.27, 0.58, s * 0.13);
      g.add(btn);
    }
    // Torso.
    const torso = new THREE.Mesh(new THREE.BoxGeometry(0.46, 0.34, 0.44), mono);
    torso.position.set(0, 0.8, 0);
    g.add(torso);
    // Arms +12% long (whistlerArmLength), bare knuckled hands:
    // four fingers per hand, each finger two segments with a
    // knuckle sphere at the joint. The hands hang to the knees.
    const whistlerArms = [];
    const armLen = whistlerArmLength();
    for (const s of [-1, 1]) {
      const armG = new THREE.Group();
      armG.position.set(0, 0.88, s * 0.27);
      armG.rotation.x = s * 0.72; // hang down and out; the hand lands at knee height
      const upper = new THREE.Mesh(new THREE.CylinderGeometry(0.04, 0.035, armLen * 0.51, 8), mono);
      upper.position.y = -armLen * 0.255;
      armG.add(upper);
      const elbow = new THREE.Mesh(new THREE.SphereGeometry(0.048, 8, 8), monoSoft);
      elbow.position.y = -armLen * 0.51;
      armG.add(elbow);
      const fore = new THREE.Mesh(new THREE.CylinderGeometry(0.035, 0.03, armLen * 0.49, 8), mono);
      fore.position.y = -armLen * 0.755;
      armG.add(fore);
      const hand = new THREE.Group();
      hand.position.y = -armLen;
      const palm = new THREE.Mesh(new THREE.SphereGeometry(0.075, 10, 8), skin);
      palm.scale.set(1, 0.8, 1.15);
      hand.add(palm);
      for (let f = 0; f < 4; f++) { // the 1928 count: four fingers
        const finger = new THREE.Group();
        finger.position.set(0.01, -0.05, -0.048 + f * 0.032);
        const seg1 = new THREE.Mesh(new THREE.CylinderGeometry(0.016, 0.015, 0.05, 6), skin);
        seg1.position.y = -0.025;
        finger.add(seg1);
        const knuckle = new THREE.Mesh(new THREE.SphereGeometry(0.022, 8, 6), skin); // the knuckle: a joint that reads
        knuckle.position.y = -0.05;
        finger.add(knuckle);
        const seg2 = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.012, 0.045, 6), skin);
        seg2.position.set(0.008, -0.072, 0);
        seg2.rotation.z = 0.35; // fingers curl a little at the knuckle
        finger.add(seg2);
        hand.add(finger);
      }
      armG.add(hand);
      g.add(armG);
      whistlerArms.push(armG);
    }
    // The head: round, with round ears, at 1 : 2.2 against the whole.
    const headG = new THREE.Group();
    headG.position.set(0.06, WHISTLER_TOTAL_H - HD / 2, 0);
    const head = new THREE.Mesh(new THREE.SphereGeometry(HD / 2, 18, 14), mono);
    headG.add(head);
    for (const s of [-1, 1]) {
      const ear = new THREE.Mesh(new THREE.CylinderGeometry(0.2, 0.2, 0.05, 16), mono);
      ear.rotation.z = Math.PI / 2; // the disc faces forward, as drawn in 1928
      ear.position.set(-0.02, 0.3, s * 0.19);
      headG.add(ear);
      const inner = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.12, 0.056, 12), monoSoft);
      inner.rotation.z = Math.PI / 2;
      inner.position.set(-0.02, 0.3, s * 0.19);
      headG.add(inner);
    }
    // The face patch and muzzle, pale against the black.
    const face = new THREE.Mesh(new THREE.SphereGeometry(0.3, 14, 12), pale);
    face.scale.set(0.55, 0.78, 0.92);
    face.position.set(0.17, -0.07, 0);
    headG.add(face);
    const nose = new THREE.Mesh(new THREE.SphereGeometry(0.055, 10, 8), monoSoft);
    nose.position.set(0.44, -0.03, 0);
    headG.add(nose);
    // Pie-cut eyes, one per side, each with its OWN material so the
    // split blink can close them one at a time; each carries a
    // single eye-shine point (a basic material, deliberately NOT in
    // the fade's mat list — the shine stays lit while he is faded).
    const whistlerEyes = {};
    for (const s of [-1, 1]) {
      const eyeG = new THREE.Group();
      eyeG.position.set(0.31, 0.1, s * 0.13);
      const white = new THREE.Mesh(new THREE.SphereGeometry(0.085, 10, 10), mat(0xf2f2f2, 0x888888, 0.6));
      white.scale.set(0.45, 1.25, 0.8);
      eyeG.add(white);
      const pupil = new THREE.Mesh(new THREE.SphereGeometry(0.045, 8, 8), mat(0x060606, 0x000000, 0));
      pupil.scale.set(0.4, 1.1, 0.7);
      pupil.position.set(0.028, -0.01, 0);
      eyeG.add(pupil);
      const notch = new THREE.Mesh(new THREE.BoxGeometry(0.02, 0.05, 0.05), mat(0xf2f2f2, 0x888888, 0.6));
      notch.position.set(0.032, 0.045, 0.012);
      notch.rotation.x = 0.5; // the pie cut, taken out of the pupil's top
      eyeG.add(notch);
      const shine = new THREE.Mesh(new THREE.SphereGeometry(0.016, 6, 6),
        new THREE.MeshBasicMaterial({ color: 0xffffff })); // NOT via mat(): never faded
      shine.position.set(0.042, 0.032, 0.01);
      eyeG.add(shine);
      headG.add(eyeG);
      if (s > 0) whistlerEyes.left = eyeG; else whistlerEyes.right = eyeG;
    }
    // The grin: widened 15% (whistlerGrinWidth), upper teeth only,
    // slightly uneven. Held past disengage by syncWhistler.
    const grinG = new THREE.Group();
    grinG.position.set(0.36, -0.16, 0);
    grinG.rotation.y = Math.PI / 2;
    const mouth = new THREE.Mesh(new THREE.CircleGeometry(whistlerGrinWidth() / 2, 16), mat(0x050505, 0x000000, 0));
    mouth.scale.set(1, 0.55, 1);
    grinG.add(mouth);
    const lip = new THREE.Mesh(new THREE.TorusGeometry(whistlerGrinWidth() / 2, 0.013, 6, 20, Math.PI), mat(0xd9d9d9, 0x444444, 0.4));
    lip.rotation.x = Math.PI; // the arc opens upward: a grin, not a frown
    lip.scale.set(1, 0.55, 1);
    lip.position.y = 0.01;
    grinG.add(lip);
    const toothHeights = [0.055, 0.07, 0.048, 0.066, 0.052]; // slightly uneven, on purpose
    toothHeights.forEach((th, i) => {
      const tooth = new THREE.Mesh(new THREE.BoxGeometry(0.045, th, 0.018), pale);
      tooth.position.set(-whistlerGrinWidth() * 0.32 + i * whistlerGrinWidth() * 0.16, -th / 2 + 0.012, 0.006);
      grinG.add(tooth);
    });
    grinG.visible = false;
    headG.add(grinG);
    g.add(headG);
    // The tail: its own articulated chain of WHISTLER_TAIL_SEGMENTS
    // links, +30% long — animated against his turn by syncWhistler.
    const tailSegs = [];
    let tailParent = new THREE.Group();
    tailParent.position.set(-0.26, 0.55, 0);
    g.add(tailParent);
    const segLen = whistlerTailLength() / WHISTLER_TAIL_SEGMENTS;
    for (let i = 0; i < WHISTLER_TAIL_SEGMENTS; i++) {
      const segG = new THREE.Group();
      if (i > 0) segG.position.x = -segLen;
      const seg = new THREE.Mesh(new THREE.CylinderGeometry(0.02 - i * 0.002, 0.022 - i * 0.002, segLen, 6), monoSoft);
      seg.rotation.z = Math.PI / 2;
      seg.position.x = -segLen / 2;
      segG.add(seg);
      tailParent.add(segG);
      tailSegs.push(segG);
      tailParent = segG;
    }
    g.userData.whistlerLegs = whistlerLegs;
    g.userData.whistlerArms = whistlerArms;
    g.userData.whistlerEyes = whistlerEyes;
    g.userData.whistlerGrin = grinG;
    g.userData.whistlerTail = tailSegs;
    g.userData.whistlerHead = headG;
  }
'''

SYNC_WHISTLER = '''
// THE WHISTLER (F-GAME-90 slice 1, EE 1589): the flicker's redesign
// animation — split blink, held grin, lagging tail chain, absolute
// stillness, mid-stride re-entry. All timing reads the pure helpers
// in world.js; the shipped accel model and phase behaviour are
// untouched — this is only how the mesh wears them.
const whistlerWhistleAt = new Map(); // monster id -> last whistle (ms)
function syncWhistler(m, mesh, now, dt) {
  const u = mesh.userData;
  if (!u.whistlerTail) return;
  // Gesture clock: advances only while he moves — frozen whole in
  // the stillness, so he resumes MID-gesture, never from a reset.
  const p = monsterWorldPos(m);
  const moved = u.whistlerLastPos ? Math.hypot(p.x - u.whistlerLastPos.x, p.z - u.whistlerLastPos.z) : 0;
  u.whistlerLastPos = { x: p.x, z: p.z };
  u.whistlerGesture = whistlerGesturePhase(u.whistlerGesture || 0, moved > 0.001, dt);
  const gp = u.whistlerGesture || 0;
  if (u.whistlerLegs) u.whistlerLegs.forEach((leg, i) => { leg.rotation.z = Math.sin(gp + i * Math.PI) * 0.45; });
  if (u.whistlerArms) u.whistlerArms.forEach((arm, i) => { arm.rotation.z = Math.sin(gp + i * Math.PI) * 0.22; });
  // The tail decides separately: it follows the heading he had
  // WHISTLER_TAIL_LAG_MS ago, link by link down the chain.
  u.whistlerHeadingHist = u.whistlerHeadingHist || [];
  u.whistlerHeadingHist.push({ t: now, h: m.heading || 0 });
  while (u.whistlerHeadingHist.length > 2 && u.whistlerHeadingHist[1].t <= now - WHISTLER_TAIL_LAG_MS) u.whistlerHeadingHist.shift();
  const lagYaw = angleWrap((u.whistlerHeadingHist[0].h || 0) - (m.heading || 0));
  u.whistlerTail.forEach((seg, i) => { seg.rotation.y = lagYaw * (0.55 + i * 0.14) + Math.sin(gp - i * 0.7) * 0.1; });
  // The split blink — never together, never while out of phase.
  const blink = whistlerBlinkState(now, !sub.monsterVisible(m));
  if (u.whistlerEyes) {
    u.whistlerEyes.left.scale.y = blink.leftClosed ? 0.08 : 1;
    u.whistlerEyes.right.scale.y = blink.rightClosed ? 0.08 : 1;
  }
  // The grin holds 2.5 s past disengage.
  const engagedNow = !!(m.engaged || m.aggro);
  if (u.whistlerWasEngaged && !engagedNow) u.whistlerDisengagedAt = now;
  u.whistlerWasEngaged = engagedNow;
  const sinceDis = u.whistlerDisengagedAt === undefined ? null : now - u.whistlerDisengagedAt;
  if (u.whistlerGrin) u.whistlerGrin.visible = whistlerGrinActive(engagedNow, sinceDis);
  // Re-entry: he materializes mid-stride — one frame of slide
  // before the accel curve catches him, legs caught mid-step.
  const visNow = sub.monsterVisible(m);
  if (visNow && u.whistlerWasVisible === false) u.whistlerSlide = WHISTLER_REENTRY_SLIDE_FRAMES;
  u.whistlerWasVisible = visNow;
  if ((u.whistlerSlide || 0) > 0) {
    u.whistlerSlide -= 1;
    const h = m.heading || 0;
    mesh.position.x -= Math.cos(h) * WHISTLER_REENTRY_SLIDE_CELLS * 2;
    mesh.position.z -= Math.sin(h) * WHISTLER_REENTRY_SLIDE_CELLS * 2;
    if (u.whistlerLegs) { u.whistlerLegs[0].rotation.z = 0.5; u.whistlerLegs[1].rotation.z = -0.5; }
  }
}

function syncMonsterMeshes(dt) {'''

patch(D / "game3.js", [
    ('''  strikeKill() {''',
     '''  whistlerWhistle() {
    // THE WHISTLER (F-GAME-90 slice 1, EE 1589): four notes of a
    // familiar-feeling tune in tempo, the fifth a quarter-tone flat,
    // then one beat of silence too long. Synthesized from this same
    // kit — no asset. The peak is whistleGainAt(distance): a
    // constant, NOT the distance falloff other sounds use — the
    // whistle stays present however far away he is.
    if (!this.ctx || this.muted) return;
    this.stats.whistles = (this.stats.whistles || 0) + 1;
    for (let i = 0; i < WHISTLE_SEMITONES.length; i++) {
      const delay = i * (WHISTLE_NOTE_MS / 1000);
      this.tone(whistleNoteHz(i), { type: "sine", peak: whistleGainAt(0), decay: 0.34, delay });
      this.tone(whistleNoteHz(i) * 2, { type: "sine", peak: whistleGainAt(0) * 0.3, decay: 0.2, delay });
    }
  },
  strikeKill() {''', 1),
    (OLD_FLICKER_BRANCH, NEW_FLICKER_BRANCH, 1),
    ('''  flicker: { name: "THE FLICKER", epithet: "a glimmer that never learned to stay — strike it on the stop, or snare it and watch it settle" },''',
     '''  flicker: { name: "THE WHISTLER", epithet: "the flicker, kept too long in the dark — it whistles the songs from home, a little wrong; strike it on the stop, and do not trust the grin" },''', 1),
    ('''function syncMonsterMeshes(dt) {''', SYNC_WHISTLER, 1),
    ('''        banterLastGlimpseAt = bNow;''',
     '''        banterLastGlimpseAt = bNow;
        // THE WHISTLER: a glimpse of him comes with the whistle —
        // once per glimpse-cycle per thing, never a chorus.
        if (m.kind === "flicker" && bNow - (whistlerWhistleAt.get(m.id) || -Infinity) > 9000) {
          whistlerWhistleAt.set(m.id, bNow);
          sfx.whistlerWhistle();
        }''', 1),
    ('''      const s = (m.kind === "guardian" ? 1.7 : m.kind === "husk" ? 1.3 : m.kind === "flicker" ? 0.8 : m.kind === "bracehold" ? 1.1 : 1) * (1 + Math.sin(now / 260) * 0.05) * (1 + (m.fightStage || 0) * 0.26);''',
     '''      const s = (m.kind === "guardian" ? 1.7 : m.kind === "husk" ? 1.3 : m.kind === "flicker" ? 0.8 : m.kind === "bracehold" ? 1.1 : 1) * (m.kind === "flicker" ? 1 : (1 + Math.sin(now / 260) * 0.05)) * (1 + (m.fightStage || 0) * 0.26); // THE WHISTLER breathes NEVER — the flicker's scale carries no breath factor (F-GAME-90: idle is absolute stillness)''', 1),
    ('''      if (m.kind === "flicker") mesh.userData.strobe = !m._flickerBursting;''',
     '''      if (m.kind === "flicker") mesh.userData.strobe = !m._flickerBursting;
      if (m.kind === "flicker") syncWhistler(m, mesh, now, dt); // THE WHISTLER: blink, grin, tail, stillness, slide''', 1),
    ('''      cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong''',
     '''      if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90)''', 1),
])

# ---------------------------------------------------------------- test3.mjs
TEST_SECTION = '''
// --- THE WHISTLER (F-GAME-90 slice 1, EE 1589): the flicker redesigned --
{
  console.log("\\n== THE WHISTLER (flicker redesign, F-GAME-90) ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const meshSrc = gameSrc.slice(gameSrc.indexOf("function buildMonsterMesh"), gameSrc.indexOf("const MONSTER_INTROS"));
  const fb = meshSrc.slice(meshSrc.indexOf('if (kind === "flicker")'));

  // Proportions, exactly as designed (§3.1).
  check("whistler: head-to-body is 1:2.2 (total / head diameter)",
    Math.abs(WHISTLER_TOTAL_H / WHISTLER_HEAD_D - WHISTLER_HEAD_TO_BODY_RATIO) < 1e-9 &&
    WHISTLER_HEAD_TO_BODY_RATIO === 2.2, `ratio=${WHISTLER_TOTAL_H / WHISTLER_HEAD_D}`);
  check("whistler: arms are +12% (whistlerArmLength = base x 1.12)",
    WHISTLER_ARM_FACTOR === 1.12 && Math.abs(whistlerArmLength() - WHISTLER_ARM_BASE * 1.12) < 1e-12);
  check("whistler: tail is +30% and an articulated chain of 6 links, lagging ~0.4 s",
    WHISTLER_TAIL_FACTOR === 1.3 && Math.abs(whistlerTailLength() - WHISTLER_TAIL_BASE * 1.3) < 1e-12 &&
    WHISTLER_TAIL_SEGMENTS === 6 && WHISTLER_TAIL_LAG_MS === 400);

  // The split blink: left, then right 180–260 ms later, never together,
  // never while out of phase.
  check("whistler: blink offset is inside the designed 180–260 ms band",
    WHISTLER_BLINK_OFFSET_MS >= 180 && WHISTLER_BLINK_OFFSET_MS <= 260, `offset=${WHISTLER_BLINK_OFFSET_MS}`);
  {
    let together = 0, leftSeen = 0, rightSeen = 0, orderOk = true;
    let firstLeft = -1, firstRight = -1;
    for (let t = 0; t < WHISTLER_BLINK_CYCLE_MS; t += 5) {
      const b = whistlerBlinkState(t, false);
      if (b.leftClosed && b.rightClosed) together++;
      if (b.leftClosed) { leftSeen++; if (firstLeft < 0) firstLeft = t; }
      if (b.rightClosed) { rightSeen++; if (firstRight < 0) firstRight = t; }
    }
    if (!(firstLeft >= 0 && firstRight > firstLeft)) orderOk = false;
    check("whistler: the blink is split — left first, right later, never together in a full cycle",
      together === 0 && leftSeen > 0 && rightSeen > 0 && orderOk,
      `together=${together} left=${leftSeen} right=${rightSeen} firstL=${firstLeft} firstR=${firstRight}`);
    let anyClosedOutOfPhase = 0;
    for (let t = 0; t < WHISTLER_BLINK_CYCLE_MS; t += 25) {
      const b = whistlerBlinkState(t, true);
      if (b.leftClosed || b.rightClosed) anyClosedOutOfPhase++;
    }
    check("whistler: out of phase he does not blink at all (eyes open, unblinking)",
      anyClosedOutOfPhase === 0);
  }

  // The grin: +15% wide, held 2.5 s past disengage.
  check("whistler: grin widened 15% and held exactly 2.5 s past disengage",
    WHISTLER_GRIN_FACTOR === 1.15 && Math.abs(whistlerGrinWidth() - WHISTLER_GRIN_BASE_W * 1.15) < 1e-12 &&
    WHISTLER_GRIN_HOLD_MS === 2500 &&
    whistlerGrinActive(true, null) === true &&
    whistlerGrinActive(false, 2499) === true &&
    whistlerGrinActive(false, 2500) === true &&
    whistlerGrinActive(false, 2501) === false &&
    whistlerGrinActive(false, null) === false);

  // Stillness: the shipped stop (6 ticks x 650 ms) sits inside the 4 s
  // cap; the gesture clock freezes whole and resumes mid-gesture.
  check("whistler: idle stillness cap is 4 s and the shipped stop (3.9 s) fits inside it",
    WHISTLER_IDLE_STILL_MAX_MS === 4000 && FLICKER_STOP_TICKS * 650 <= WHISTLER_IDLE_STILL_MAX_MS,
    `stop=${FLICKER_STOP_TICKS * 650}ms`);
  check("whistler: the gesture clock freezes while still and resumes mid-gesture (never resets)",
    whistlerGesturePhase(1.3, false, 0.5) === 1.3 &&
    whistlerGesturePhase(1.3, true, 0.5) === 1.3 + 3.5 &&
    whistlerGesturePhase(whistlerGesturePhase(2.0, false, 1.0), true, 0.25) === 2.0 + 1.75);
  check("whistler: re-entry slide is exactly one frame",
    WHISTLER_REENTRY_SLIDE_FRAMES === 1 && WHISTLER_REENTRY_SLIDE_CELLS > 0);

  // The whistle: semitones [0,2,4,7,9], the fifth a quarter-tone flat,
  // one beat of silence too long, no distance falloff.
  check("whistler: the whistle's first four notes are true to the tune's semitones",
    WHISTLE_SEMITONES.slice(0, 4).every((s, i) => Math.abs(whistleNoteHz(i) - WHISTLE_BASE_HZ * Math.pow(2, s / 12)) < 1e-9));
  check("whistler: the fifth note is a quarter-tone flat (-50 cents) against its true pitch",
    Math.abs(whistleNoteHz(4) - WHISTLE_BASE_HZ * Math.pow(2, (WHISTLE_SEMITONES[4] - 0.5) / 12)) < 1e-9 &&
    WHISTLE_FLAT_CENTS === -50 &&
    whistleNoteHz(4) < WHISTLE_BASE_HZ * Math.pow(2, WHISTLE_SEMITONES[4] / 12));
  check("whistler: after the flat note, silence one beat too long (two beats)",
    WHISTLE_TRAILING_SILENCE_MS === WHISTLE_NOTE_MS * 2, `silence=${WHISTLE_TRAILING_SILENCE_MS} note=${WHISTLE_NOTE_MS}`);
  check("whistler: whistle volume does NOT fall off with distance",
    whistleGainAt(0) === WHISTLE_GAIN && whistleGainAt(5) === WHISTLE_GAIN && whistleGainAt(50) === WHISTLE_GAIN);

  // The shipped behaviour is untouched: phase, accel, ceilings.
  check("whistler: the flicker's phase behaviour and accel entry stand (monsterVisible + MONSTER_ACCEL untouched)",
    MONSTER_ACCEL.flicker === 2.0 && monsterAccelFor({ kind: "flicker" }) === 2.0);
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const f = s.spawnMonster("nova", 10, 10, "flicker");
    f._flickerBursting = true; f.phase = 0;
    check("whistler: while bursting he glimpses on phase 2 only (shipped phase rule)",
      s.monsterVisible(f) === false && (f.phase = 2, s.monsterVisible(f) === true));
    f._flickerBursting = false; f.phase = 0;
    check("whistler: at rest he is fully shown, in every phase (shipped phase rule)",
      s.monsterVisible(f) === true);
  }

  // View-source pins: the care is IN the mesh, not promised around it.
  check("whistler: the mesh is built whole in the flicker branch (cleared shared parts, monochrome)",
    fb.includes("g.clear()") && fb.includes("THE WHISTLER") && fb.includes("WHISTLER_HEAD_D"));
  check("whistler: bare knuckled hands — four fingers, knuckle spheres, no gloves",
    fb.includes("the 1928 count: four fingers") && fb.includes("knuckle") && fb.includes("skin") &&
    !/glove/i.test(fb));
  check("whistler: teeth in the grin — upper row, slightly uneven heights",
    fb.includes("toothHeights") && fb.includes("[0.055, 0.07, 0.048, 0.066, 0.052]") && fb.includes("whistlerGrinWidth()"));
  check("whistler: one eye-shine point per eye, built OUTSIDE the fade's mat list (lit while faded)",
    (fb.match(/MeshBasicMaterial/g) || []).length >= 1 && fb.includes("NOT via mat(): never faded") &&
    fb.includes("whistlerEyes.left") && fb.includes("whistlerEyes.right"));
  check("whistler: the tail is an articulated chain in the mesh (WHISTLER_TAIL_SEGMENTS links)",
    fb.includes("WHISTLER_TAIL_SEGMENTS") && fb.includes("whistlerTailLength()") && fb.includes("g.userData.whistlerTail"));
  check("whistler: button shorts (two white buttons) and oversized shoes are in the mesh",
    fb.includes("Button shorts") && fb.includes("btn") && fb.includes("oversized: a full head-width long"));
  check("whistler: syncWhistler wears the design — split blink, tail lag, grin hold, one-frame slide",
    gameSrc.includes("function syncWhistler(m, mesh, now, dt)") &&
    gameSrc.includes("whistlerBlinkState(now, !sub.monsterVisible(m))") &&
    gameSrc.includes("WHISTLER_TAIL_LAG_MS") &&
    gameSrc.includes("whistlerGrinActive(engagedNow, sinceDis)") &&
    gameSrc.includes("WHISTLER_REENTRY_SLIDE_FRAMES"));
  check("whistler: no breath and no charm motion for the flicker (absolute stillness)",
    gameSrc.includes('m.kind === "flicker" ? 1 : (1 + Math.sin(now / 260) * 0.05)') &&
    gameSrc.includes('if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt);'));
  check("whistler: the whistle is synthesized in the sfx kit and fired on a glimpse, with a per-thing cooldown",
    gameSrc.includes("whistlerWhistle()") && gameSrc.includes("whistleNoteHz(i)") &&
    gameSrc.includes("whistleGainAt(0)") && gameSrc.includes("sfx.whistlerWhistle();") &&
    gameSrc.includes("whistlerWhistleAt"));
  check("whistler: his intro card names him THE WHISTLER",
    gameSrc.includes('flicker: { name: "THE WHISTLER"'));
}

'''

patch(D / "test3.mjs", [
    ('''mesaRises, FLICKER_BURST_TICKS, FLICKER_STOP_TICKS, FLICKER_SNARED_STOP_TICKS, flickerCycleTicks,''',
     '''mesaRises, FLICKER_BURST_TICKS, FLICKER_STOP_TICKS, FLICKER_SNARED_STOP_TICKS, flickerCycleTicks,
  WHISTLER_HEAD_D, WHISTLER_TOTAL_H, WHISTLER_HEAD_TO_BODY_RATIO, WHISTLER_ARM_BASE, WHISTLER_ARM_FACTOR, whistlerArmLength, WHISTLER_TAIL_BASE, WHISTLER_TAIL_FACTOR, WHISTLER_TAIL_SEGMENTS, WHISTLER_TAIL_LAG_MS, whistlerTailLength, WHISTLER_BLINK_CYCLE_MS, WHISTLER_BLINK_CLOSE_MS, WHISTLER_BLINK_OFFSET_MS, whistlerBlinkState, WHISTLER_GRIN_BASE_W, WHISTLER_GRIN_FACTOR, whistlerGrinWidth, WHISTLER_GRIN_HOLD_MS, whistlerGrinActive, WHISTLER_IDLE_STILL_MAX_MS, WHISTLER_REENTRY_SLIDE_FRAMES, WHISTLER_REENTRY_SLIDE_CELLS, whistlerGesturePhase, WHISTLE_BASE_HZ, WHISTLE_SEMITONES, WHISTLE_FLAT_CENTS, WHISTLE_NOTE_MS, WHISTLE_TRAILING_SILENCE_MS, WHISTLE_GAIN, whistleNoteHz, whistleGainAt,''', 1),
    ('''    gameSrc.includes('flicker: { name: "THE FLICKER"') &&''',
     '''    gameSrc.includes('flicker: { name: "THE WHISTLER"') && // F-GAME-90: the redesign renames him on his own card (re-pinned EE 1589, assertion unchanged in kind)''', 1),
    ('''\n\n// --- THE BRACEHOLD (monster stream, EE 1409 design)''',
     TEST_SECTION + '''
// --- THE BRACEHOLD (monster stream, EE 1409 design)''', 1),
])
print("all patches applied")
