#!/usr/bin/env python3
from pathlib import Path
p = Path.home() / "nf-build-ee1710/builds/demo163/game3.js"
s = p.read_text(encoding="utf-8")

def rep(old, new, n=1):
    global s
    assert s.count(old) == n, f"anchor count {s.count(old)} != {n}: {old[:80]!r}"
    s = s.replace(old, new, n)

# 1) sfx: the hum, after captainBreath, before strikeKill.
rep("""
  strikeKill() {""",
"""
  honeybearHum() {
    // THE HONEYBEAR (F-GAME-90 slice 3, EE 1709): a hum in the
    // bear's register — the notes arrive in the right order but
    // with the gaps wrong: the rests are where the notes should
    // be, once per phrase (honeybearHumPhrase, world.js: exactly
    // one null slot). Synthesized from this same kit — no asset.
    // The rest slot still takes its time: the phrase's length is
    // unchanged, only its note is missing.
    if (!this.ctx || this.muted) return;
    this.stats.honeybearHums = (this.stats.honeybearHums || 0) + 1;
    const phrase = honeybearHumPhrase();
    for (let i = 0; i < phrase.length; i++) {
      const hz = honeybearHumNoteHz(i);
      if (hz === null) continue; // the rest where a note should be
      const delay = i * (HONEYBEAR_HUM_NOTE_MS / 1000);
      this.tone(hz, { type: "sine", peak: HONEYBEAR_HUM_GAIN, decay: 0.5, delay });
      this.tone(hz / 2, { type: "sine", peak: HONEYBEAR_HUM_GAIN * 0.4, decay: 0.5, delay });
    }
  },
  strikeKill() {""")

# 2) buildMonsterMesh: the surface branch, before the husk branch.
SURF = r'''  if (kind === "surface") {
    // THE HONEYBEAR (F-GAME-90 slice 3, EE 1709): the glimmer
    // rebuilt whole as Shepard's 1926 bear of
    // MONSTER-REDESIGN-UNCANNY §3.2 — round belly, small ears,
    // dot-eyed, unclothed (no shirt: the absence is the first
    // wrong note). The shared brick parts are cleared; this kind
    // is built from its own parts, below. The kind id stays
    // "surface" and the shipped fight stands; this is body,
    // gait, timing and voice only.
    g.clear();
    const fur = mat(0x8a6a34, 0x2a1a05, 0.35); // warm honey-brown, a loved toy's coat
    const furSoft = mat(0xa8843e, 0x33200a, 0.3);
    const muzzleM = mat(0xc8a86a, 0x443311, 0.3);
    const seamM = mat(0x3a2a16, 0x110a02, 0.4); // the seam's dark thread
    // Legs on pivoted groups (the walk lives in the pivot), feet
    // with paw pads — the care a drawing skips and an eye checks.
    const honeybearLegs = [];
    for (const sd of [-1, 1]) {
      const legG = new THREE.Group();
      legG.position.set(0, 0.42, sd * 0.24);
      const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.09, 0.08, 0.34, 8), fur);
      leg.position.y = -0.17;
      legG.add(leg);
      const foot = new THREE.Mesh(new THREE.SphereGeometry(0.13, 10, 8), furSoft);
      foot.scale.set(1.5, 0.55, 1.0);
      foot.position.set(0.07, -0.36, 0);
      legG.add(foot);
      // Paw pads: one main pad and three toe pads on the foot's
      // underside-front, dark against the fur.
      const padM = mat(0x2e2012, 0x0d0802, 0.3);
      const mainPad = new THREE.Mesh(new THREE.SphereGeometry(0.05, 8, 6), padM);
      mainPad.scale.set(1.2, 0.4, 1);
      mainPad.position.set(0.13, -0.4, 0);
      legG.add(mainPad);
      for (let tI = 0; tI < 3; tI++) {
        const toePad = new THREE.Mesh(new THREE.SphereGeometry(0.022, 6, 6), padM);
        toePad.scale.set(1, 0.4, 1);
        toePad.position.set(0.19, -0.4, -0.05 + tI * 0.05);
        legG.add(toePad);
      }
      g.add(legG);
      honeybearLegs.push(legG);
    }
    // The round belly — Shepard's silhouette — carrying the
    // stitched seam down its front: he is a toy that was loved,
    // and the seam is the care and the dread in one line. The
    // belly is the breath's target (syncHoneybear swells it);
    // the head never breathes.
    const belly = new THREE.Mesh(new THREE.SphereGeometry(0.52, 16, 12), furSoft);
    belly.scale.set(1.02, 0.95, 0.98);
    belly.position.set(0.02, 0.88, 0);
    g.add(belly);
    const torsoH = new THREE.Mesh(new THREE.SphereGeometry(0.44, 14, 10), fur);
    torsoH.scale.set(1.0, 0.9, 0.95);
    torsoH.position.set(-0.04, 1.28, 0);
    g.add(torsoH);
    // The belly seam: a vertical thread line with cross-stitches
    // down the belly's front (+x, the mesh's facing side).
    const seamLine = new THREE.Mesh(new THREE.BoxGeometry(0.02, 0.78, 0.025), seamM);
    seamLine.position.set(0.52, 0.88, 0);
    g.add(seamLine);
    for (let st = 0; st < 6; st++) {
      const stitch = new THREE.Mesh(new THREE.BoxGeometry(0.02, 0.03, 0.11), seamM);
      stitch.position.set(0.53, 0.56 + st * 0.13, 0);
      stitch.rotation.x = (st % 2 === 0 ? 0.5 : -0.5); // hand-sewn: the crosses alternate, slightly irregular
      g.add(stitch);
    }
    // Arms: short, hanging at the belly's sides.
    const honeybearArms = [];
    for (const sd of [-1, 1]) {
      const armG = new THREE.Group();
      armG.position.set(0, 1.32, sd * 0.46);
      armG.rotation.x = sd * 0.55; // hang down and out
      const arm = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.06, 0.4, 8), fur);
      arm.position.y = -0.2;
      armG.add(arm);
      const paw = new THREE.Mesh(new THREE.SphereGeometry(0.09, 8, 8), furSoft);
      paw.scale.set(1, 0.85, 1.1);
      paw.position.y = -0.44;
      armG.add(paw);
      g.add(armG);
      honeybearArms.push(armG);
    }
    // The head: 10% too large (honeybearHeadD), small ears, a
    // muzzle — and it stays SOLID while the body shimmers: every
    // head material is built directly, NOT via mat(), so the
    // glimpse fade's mat list never holds them; syncHoneybear
    // wears their opacity from honeybearHeadOpacity. The tilt
    // (6 degrees, never correcting) is syncHoneybear's to wear
    // on this group.
    const headMatH = new THREE.MeshLambertMaterial({ color: 0x9a7438, emissive: 0x2a1a05, emissiveIntensity: 0.35, transparent: true, opacity: 0 }); // NOT via mat(): the head stays solid while the body shimmers
    const headSoftH = new THREE.MeshLambertMaterial({ color: 0xc8a86a, emissive: 0x443311, emissiveIntensity: 0.3, transparent: true, opacity: 0 }); // NOT via mat(): solid head
    const eyeDarkH = new THREE.MeshLambertMaterial({ color: 0x120c04, emissive: 0x000000, emissiveIntensity: 0, transparent: true, opacity: 0 }); // NOT via mat(): solid head
    const honeybearHeadMats = [headMatH, headSoftH, eyeDarkH];
    const headG = new THREE.Group();
    headG.position.set(0.08, HONEYBEAR_TOTAL_H - honeybearHeadD() / 2, 0);
    const head = new THREE.Mesh(new THREE.SphereGeometry(honeybearHeadD() / 2, 18, 14), headMatH);
    headG.add(head);
    for (const sd of [-1, 1]) { // small ears, Shepard's round pair
      const ear = new THREE.Mesh(new THREE.SphereGeometry(0.11, 10, 8), headMatH);
      ear.position.set(-0.04, honeybearHeadD() * 0.38, sd * honeybearHeadD() * 0.34);
      headG.add(ear);
      const inner = new THREE.Mesh(new THREE.SphereGeometry(0.06, 8, 6), headSoftH);
      inner.position.set(0.03, honeybearHeadD() * 0.38, sd * honeybearHeadD() * 0.36);
      headG.add(inner);
    }
    const muzzle = new THREE.Mesh(new THREE.SphereGeometry(0.16, 12, 10), headSoftH);
    muzzle.scale.set(0.8, 0.7, 1.0);
    muzzle.position.set(honeybearHeadD() * 0.36, -0.08, 0);
    headG.add(muzzle);
    const noseH = new THREE.Mesh(new THREE.SphereGeometry(0.045, 8, 6), eyeDarkH);
    noseH.scale.set(0.6, 0.8, 1.2);
    noseH.position.set(honeybearHeadD() * 0.5, -0.02, 0);
    headG.add(noseH);
    // The eyes: Shepard's dot eyes — but ONE dot is a stitch.
    // The +z eye is a point (a dot); the -z eye is an X — two
    // thin crossed bars where the other is a point. Each eye is
    // its own group so the gaze (syncHoneybear) can wear the
    // ~4-degree offset past the fox on both.
    const honeybearEyes = {};
    {
      const dotG = new THREE.Group();
      dotG.position.set(honeybearHeadD() * 0.42, 0.06, 0.13);
      const dot = new THREE.Mesh(new THREE.SphereGeometry(0.032, 8, 8), eyeDarkH); // the dot eye: a point
      dot.scale.set(0.5, 1, 1);
      dotG.add(dot);
      headG.add(dotG);
      honeybearEyes.dot = dotG;
      const stitchG = new THREE.Group();
      stitchG.position.set(honeybearHeadD() * 0.42, 0.06, -0.13);
      for (const rz of [Math.PI / 4, -Math.PI / 4]) { // the stitch eye: an X where the other is a point
        const bar = new THREE.Mesh(new THREE.BoxGeometry(0.02, 0.085, 0.018), eyeDarkH);
        bar.rotation.x = rz;
        stitchG.add(bar);
      }
      headG.add(stitchG);
      honeybearEyes.stitch = stitchG;
    }
    g.add(headG);
    g.userData.honeybearHead = headG;
    g.userData.honeybearBelly = belly;
    g.userData.honeybearBellyBase = { x: 1.02, y: 0.95, z: 0.98 };
    g.userData.honeybearEyes = honeybearEyes;
    g.userData.honeybearLegs = honeybearLegs;
    g.userData.honeybearArms = honeybearArms;
    g.userData.honeybearHeadMats = honeybearHeadMats;
  }
'''
rep('''  if (kind === "husk") {''', SURF + '''  if (kind === "husk") {''')

# 3) glimpse hum trigger, beside the Whistler's glimpse whistle.
rep(
"""        if (m.kind === "flicker" && bNow - (whistlerWhistleAt.get(m.id) || -Infinity) > 9000) {
          whistlerWhistleAt.set(m.id, bNow);
          sfx.whistlerWhistle();
        }""",
"""        if (m.kind === "flicker" && bNow - (whistlerWhistleAt.get(m.id) || -Infinity) > 9000) {
          whistlerWhistleAt.set(m.id, bNow);
          sfx.whistlerWhistle();
        }
        // THE HONEYBEAR: a glimpse of him comes with the hum —
        // once per glimpse-cycle per thing, never a chorus.
        if (m.kind === "surface" && bNow - (honeybearHumAt.get(m.id) || -Infinity) > 9000) {
          honeybearHumAt.set(m.id, bNow);
          sfx.honeybearHum();
        }""")

# 4) syncHoneybear, before syncMonsterMeshes.
SYNC = r'''
// THE HONEYBEAR (F-GAME-90 slice 3, EE 1709): the glimmer's redesign
// animation — the head that stays solid while the body shimmers,
// the 6-degree tilt that never corrects, the stitch-vs-dot eyes
// looking ~4 degrees past the fox, the breath that moves the belly
// and not the head, and the hitch in the walk. All timing reads
// the pure helpers in world.js; the shipped phase-visibility,
// accel ceilings and fight wheel are untouched — this is only how
// the mesh wears them. F-GAME-97 composition: syncHoneybear writes
// ONLY the head group's local tilt, the eye groups' local yaw, the
// belly's scale and the limb pivots — never mesh rotation.z,
// scale.y or position — so the stance lean/crouch/shift remain
// applied by the caller's block exactly as shipped for the
// glimmer, with nothing of the Honeybear's to compose against
// them. F-GAME-96 composition: nothing here writes mesh position
// offsets at all, so the recoil/flinch offsets stand untouched.
// The through-the-vacated-space flavour (§3.2) composes the same
// way: it is a read of the shipped motion, never a new movement
// source — the body only ever occupies cells _monsterMove's
// constraint pass let it enter, so it can cross the space an
// obstacle occupied only after that obstacle is gone and the
// pass admits the cell; while the obstacle stands, the pass
// refuses the cell and the body waits at honey-slow accel.
const honeybearHumAt = new Map(); // monster id -> last hum (ms)
function syncHoneybear(m, mesh, now, dt) {
  const u = mesh.userData;
  if (!u.honeybearHead) return;
  // The tilt: 6 degrees, worn every frame, never corrected.
  u.honeybearHead.rotation.z = honeybearHeadTiltRad();
  // The solid head: the head materials are outside the fade's
  // mat list; their opacity is the presentation split itself —
  // fully solid whenever the body has any presence at all.
  const headOp = honeybearHeadOpacity(u.opacity || 0);
  if (u.honeybearHeadMats) u.honeybearHeadMats.forEach((mt) => { mt.opacity = headOp; });
  // The gaze: both eyes wear the ~4-degree offset past the fox.
  if (u.honeybearEyes) {
    u.honeybearEyes.dot.rotation.y = honeybearGazeOffsetRad();
    u.honeybearEyes.stitch.rotation.y = honeybearGazeOffsetRad();
  }
  // Breath moves the belly, not the head: the belly swells on
  // the breath scale; the head group is never scaled or bobbed.
  if (u.honeybearBelly && u.honeybearBellyBase) {
    const br = honeybearBreathScale(now);
    const bb = u.honeybearBellyBase;
    u.honeybearBelly.scale.set(bb.x * br, bb.y, bb.z * br);
  }
  // The walk: legs and arms swing on his own gesture clock,
  // which holds for a frame on the hitch step — the cycle one
  // frame short, worn in the gait itself.
  const p = monsterWorldPos(m);
  const moved = u.honeybearLastPos ? Math.hypot(p.x - u.honeybearLastPos.x, p.z - u.honeybearLastPos.z) : 0;
  u.honeybearLastPos = { x: p.x, z: p.z };
  u.honeybearGesture = honeybearGesturePhase(u.honeybearGesture || 0, moved > 0.001, dt, m._honeybearStep || 0);
  const gp = u.honeybearGesture || 0;
  if (u.honeybearLegs) u.honeybearLegs.forEach((leg, i) => { leg.rotation.z = Math.sin(gp + i * Math.PI) * 0.3; });
  if (u.honeybearArms) u.honeybearArms.forEach((arm, i) => { arm.rotation.z = Math.sin(gp + i * Math.PI) * 0.16; });
}

'''
rep("""
function syncMonsterMeshes(dt) {""", SYNC + """
function syncMonsterMeshes(dt) {""")

# 5) call site, beside syncCaptain's.
rep(
"""      if (m.kind === "guardian") syncCaptain(m, mesh, now, dt); // THE CAPTAIN: head lag, still phase, grip, fog, peg, roar-mouth""",
"""      if (m.kind === "guardian") syncCaptain(m, mesh, now, dt); // THE CAPTAIN: head lag, still phase, grip, fog, peg, roar-mouth
      if (m.kind === "surface") syncHoneybear(m, mesh, now, dt); // THE HONEYBEAR: solid head, tilt, stitch eye, gaze, belly breath, hitch""")

# 6) intro card: the redesign renames him on his own card.
rep(
"""  surface: { name: "THE GLIMMER", epithet: "a thing that lives between glimpses — strike when it shows itself" },""",
"""  surface: { name: "THE HONEYBEAR", epithet: "the glimmer, kept too long in the dark — not everything slow is safe, and not everything familiar is itself; strike when it shows itself" }, // THE HONEYBEAR (F-GAME-90 slice 3): the redesign renames him on his own card""")

p.write_text(s, encoding="utf-8")
print("game3.js edited ok")
