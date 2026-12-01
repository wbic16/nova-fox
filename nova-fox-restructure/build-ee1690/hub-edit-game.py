#!/usr/bin/env python3
"""EE 1690 BUILD — The Captain (F-GAME-90 slice 2): game3.js edits."""
from pathlib import Path
p = Path("builds/demo159/game3.js")
s = p.read_text(encoding="utf-8")

def rep(old, new, label):
    global s
    n = s.count(old)
    assert n == 1, f"{label}: anchor count {n}"
    s = s.replace(old, new)
    print(f"ok: {label}")

# A. sfx — the Captain's voice, after the Whistler's whistle.
rep(
"""  strikeKill() {""",
"""  captainHeldNote() {
    // THE CAPTAIN (F-GAME-90 slice 2, EE 1689): he does not whistle —
    // a low note, held, from nowhere in particular in the Hall, a
    // fifth below the Whistler's first note (captainNoteHz, world.js:
    // whistleNoteHz(0) = 784 Hz, -7 semitones = 523.25 Hz). One held
    // sine with its sub-octave shadow; no phrase, no falloff games.
    if (!this.ctx || this.muted) return;
    this.stats.captainNotes = (this.stats.captainNotes || 0) + 1;
    this.tone(captainNoteHz(), { type: "sine", peak: CAPTAIN_NOTE_GAIN, decay: CAPTAIN_NOTE_HOLD_MS / 1000 });
    this.tone(captainNoteHz() / 2, { type: "sine", peak: CAPTAIN_NOTE_GAIN * 0.5, decay: CAPTAIN_NOTE_HOLD_MS / 1000 });
  },
  captainPegStrike() {
    // THE CAPTAIN: the peg strikes the floor a sixteenth late against
    // his step cycle (captainPegStrikeDelayMs) — wood and iron,
    // arriving after the step it belongs to.
    if (!this.ctx || this.muted) return;
    this.stats.captainPegStrikes = (this.stats.captainPegStrikes || 0) + 1;
    const delay = captainPegStrikeDelayMs(CAPTAIN_STEP_CYCLE_MS) / 1000;
    this.noise({ peak: 0.16, decay: 0.12, freq: 300, type: "lowpass", delay });
    this.tone(64, { type: "sine", peak: 0.2, decay: 0.15, delay });
  },
  captainRoar() {
    // THE CAPTAIN: the roar, pitched a quarter-tone under the Hall's
    // own resonance (captainRoarHz, world.js).
    if (!this.ctx || this.muted) return;
    this.stats.captainRoars = (this.stats.captainRoars || 0) + 1;
    this.tone(captainRoarHz(), { type: "sawtooth", peak: 0.3, decay: 1.1, slide: -8 });
    this.noise({ peak: 0.2, decay: 0.8, freq: 200, type: "lowpass" });
  },
  captainBreath() {
    // THE CAPTAIN: the still phase's audible breath — one slow
    // exhale through the mouth, nothing more.
    if (!this.ctx || this.muted) return;
    this.stats.captainBreaths = (this.stats.captainBreaths || 0) + 1;
    this.noise({ peak: 0.07, decay: 1.4, freq: 320, type: "lowpass" });
  },
  strikeKill() {""", "sfx captain voice")

# B. The guardian mesh branch — replaced whole with the Captain build.
start_marker = '  if (kind === "guardian") {\n    g.scale.setScalar(1.7);'
end_marker = '  if (kind === "husk") {'
i = s.index(start_marker); j = s.index(end_marker)
assert i < j
captain_mesh = '''  if (kind === "guardian") {
    // THE CAPTAIN (F-GAME-90 slice 2, EE 1689): the guardian rebuilt
    // whole as the 1928 captain of MONSTER-REDESIGN-UNCANNY §3.3 —
    // bulk, belly, peg leg, captain's posture, filling the Hall door
    // the way he filled the steamboat's bridge. The shared brick
    // parts are cleared; this kind is built from its own parts,
    // below. The kind id stays "guardian" and the shipped fight
    // stands; this is body, gait, timing and voice only.
    g.clear();
    g.scale.setScalar(1.7);
    const bulk = mat(0x14100c, 0x1a0f04, 0.35); // heavy coat-dark, warm at the seams
    const bulkSoft = mat(0x241a10, 0x241205, 0.3);
    const skinC = mat(0x9a7a5c, 0x2a1a0c, 0.3); // bare hands: his own skin, no gloves
    const wood = mat(0x6a4a26, 0x201204, 0.25); // the peg's wood
    const iron = mat(0x3a3f46, 0x11141a, 0.5); // the peg's iron shoe
    // Bulk and belly: a torso that leans its weight forward, a belly
    // sphere carried low — the captain's posture, kept too long.
    const torsoC = new THREE.Mesh(new THREE.BoxGeometry(0.78, 0.72, 0.92), bulk);
    torsoC.position.set(0, 1.18, 0);
    g.add(torsoC);
    const belly = new THREE.Mesh(new THREE.SphereGeometry(0.46, 14, 12), bulkSoft);
    belly.scale.set(1.05, 0.92, 1.0);
    belly.position.set(0.14, 0.86, 0);
    g.add(belly);
    const hips = new THREE.Mesh(new THREE.BoxGeometry(0.6, 0.3, 0.78), bulk);
    hips.position.set(0, 0.62, 0);
    g.add(hips);
    // Legs: one whole leg with a boot; one PEG — on the wrong side
    // from the 1928 frames (the frames carry the peg on the other
    // side; his is here, at +z). The peg is wood with its grain
    // showing — three growth rings stood proud along the shaft —
    // and an iron shoe at its foot.
    const captainLegs = {};
    {
      const wholeG = new THREE.Group();
      wholeG.position.set(0, 0.62, -0.24);
      const shin = new THREE.Mesh(new THREE.CylinderGeometry(0.09, 0.075, 0.44, 8), bulk);
      shin.position.y = -0.24;
      wholeG.add(shin);
      const boot = new THREE.Mesh(new THREE.SphereGeometry(0.17, 10, 8), bulkSoft);
      boot.scale.set(1.5, 0.55, 0.9);
      boot.position.set(0.09, -0.52, 0);
      wholeG.add(boot);
      g.add(wholeG);
      captainLegs.whole = wholeG;
      const pegG = new THREE.Group();
      pegG.position.set(0, 0.62, 0.24); // the peg leg — the wrong side, by design
      const shaft = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.042, 0.46, 8), wood);
      shaft.position.y = -0.25;
      pegG.add(shaft);
      for (let r = 0; r < 3; r++) { // the wood grain: growth rings stood proud
        const ring = new THREE.Mesh(new THREE.TorusGeometry(0.056 - r * 0.004, 0.008, 6, 12), bulkSoft);
        ring.rotation.x = Math.PI / 2;
        ring.position.y = -0.12 - r * 0.13;
        pegG.add(ring);
      }
      const shoe = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.07, 0.13), iron); // the iron shoe
      shoe.position.set(0.04, -0.52, 0);
      pegG.add(shoe);
      g.add(pegG);
      captainLegs.peg = pegG;
    }
    // Arms with hands that can fully close: four fingers per hand,
    // each a group the still phase curls shut on nothing, slowly
    // (syncCaptain drives them from captainGripClose).
    const captainArms = [];
    const captainFingers = [];
    for (const sd of [-1, 1]) {
      const armG = new THREE.Group();
      armG.position.set(0, 1.42, sd * 0.52);
      armG.rotation.x = sd * 0.62; // hang down and out, heavy
      const upperA = new THREE.Mesh(new THREE.CylinderGeometry(0.085, 0.07, 0.42, 8), bulk);
      upperA.position.y = -0.21;
      armG.add(upperA);
      const foreA = new THREE.Mesh(new THREE.CylinderGeometry(0.065, 0.055, 0.36, 8), bulkSoft);
      foreA.position.y = -0.58;
      armG.add(foreA);
      const hand = new THREE.Group();
      hand.position.y = -0.8;
      const palm = new THREE.Mesh(new THREE.SphereGeometry(0.11, 10, 8), skinC);
      palm.scale.set(1, 0.8, 1.2);
      hand.add(palm);
      for (let f = 0; f < 4; f++) { // the 1928 count: four fingers
        const finger = new THREE.Group();
        finger.position.set(0.01, -0.07, -0.066 + f * 0.044);
        const seg = new THREE.Mesh(new THREE.CylinderGeometry(0.02, 0.017, 0.11, 6), skinC);
        seg.position.y = -0.05;
        finger.add(seg);
        hand.add(finger);
        captainFingers.push(finger);
      }
      armG.add(hand);
      g.add(armG);
      captainArms.push(armG);
    }
    // The head: 8% too small for the bulk (captainHeadD), wearing
    // the captain's cap. Small close-set eyes that track the fox
    // (syncCaptain's lagged head carries them); he never blinks.
    const headG = new THREE.Group();
    headG.position.set(0.1, CAPTAIN_TOTAL_H - captainHeadD() / 2, 0);
    const head = new THREE.Mesh(new THREE.SphereGeometry(captainHeadD() / 2, 16, 12), skinC);
    headG.add(head);
    const capTop = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.32, 0.12, 12), bulk);
    capTop.position.y = captainHeadD() * 0.32;
    headG.add(capTop);
    const capBrim = new THREE.Mesh(new THREE.CylinderGeometry(0.34, 0.34, 0.035, 12), bulkSoft);
    capBrim.position.set(0.06, captainHeadD() * 0.22, 0);
    headG.add(capBrim);
    const captainEyes = {};
    for (const sd of [-1, 1]) {
      const eyeG = new THREE.Group();
      eyeG.position.set(captainHeadD() * 0.44, 0.03, sd * 0.075); // small, close-set
      const white = new THREE.Mesh(new THREE.SphereGeometry(0.045, 8, 8), mat(0xe8e0d0, 0x665544, 0.5));
      white.scale.set(0.5, 1.1, 0.8);
      eyeG.add(white);
      const pupil = new THREE.Mesh(new THREE.SphereGeometry(0.024, 8, 8), mat(0x060606, 0x000000, 0));
      pupil.position.set(0.016, 0, 0);
      eyeG.add(pupil);
      const shine = new THREE.Mesh(new THREE.SphereGeometry(0.009, 6, 6),
        new THREE.MeshBasicMaterial({ color: 0xffffff })); // NOT via mat(): never faded
      shine.position.set(0.024, 0.014, 0.006);
      eyeG.add(shine);
      headG.add(eyeG);
      if (sd > 0) captainEyes.left = eyeG; else captainEyes.right = eyeG;
    }
    // The mouth: shut at rest; it opens ONLY for the roar
    // (syncCaptain, from captainMouthOpen). Behind it, teeth —
    // an upper row, slightly uneven.
    const mouthG = new THREE.Group();
    mouthG.position.set(captainHeadD() * 0.46, -0.11, 0);
    mouthG.rotation.y = Math.PI / 2;
    const mouthHole = new THREE.Mesh(new THREE.CircleGeometry(0.085, 12), mat(0x050505, 0x000000, 0));
    mouthHole.scale.set(1, 0.4, 1);
    mouthG.add(mouthHole);
    const captainTeeth = [];
    const toothHeightsC = [0.04, 0.052, 0.036, 0.048, 0.042]; // slightly uneven, on purpose
    toothHeightsC.forEach((th, i2) => {
      const tooth = new THREE.Mesh(new THREE.BoxGeometry(0.03, th, 0.014), mat(0xd9d2c2, 0x444038, 0.35));
      tooth.position.set(-0.055 + i2 * 0.028, -th / 2 + 0.028, 0.004);
      mouthG.add(tooth);
      captainTeeth.push(tooth);
    });
    headG.add(mouthG);
    g.add(headG);
    // Breath fog in the Hall's cold, from the mouth only, never the
    // nose: a small soft plane at the mouth, driven by syncCaptain
    // during the still phase. A basic material, NOT via mat() — the
    // fog is syncCaptain's to fade, not the glimpse fade's.
    const captainFog = new THREE.Mesh(new THREE.PlaneGeometry(0.3, 0.18),
      new THREE.MeshBasicMaterial({ color: 0xcfd8e6, transparent: true, opacity: 0, depthWrite: false }));
    captainFog.position.set(0.34, -0.11, 0);
    captainFog.rotation.y = Math.PI / 2;
    headG.add(captainFog);
    // EE 1037 (items 1+3): the Shadow bears the Heart at its chest —
    // the same shared canvas as the Deep Stone's emblem, worn where
    // the devotari figures carry their light. Its brightness is the
    // fight's tell (syncGuardianHeart): shuttered and dim, flaring
    // full in the exposure. Canon: the Heart is its weak point.
    // (Rebuilt here, after the clear, exactly as shipped.)
    const heart = new THREE.Mesh(
      new THREE.PlaneGeometry(0.66, 0.66),
      new THREE.MeshBasicMaterial({ map: heartTexture(), transparent: true,
        opacity: 0.16, depthWrite: false }));
    heart.position.set(0.5, 1.12, 0);
    heart.rotation.y = Math.PI / 2;
    g.add(heart);
    g.userData.heartMesh = heart;
    g.userData.captainHead = headG;
    g.userData.captainFace = headG; // the face itself: syncCaptain never re-expresses it (captainFaceFor)
    g.userData.captainEyes = captainEyes;
    g.userData.captainMouth = mouthG;
    g.userData.captainTeeth = captainTeeth;
    g.userData.captainFingers = captainFingers;
    g.userData.captainArms = captainArms;
    g.userData.captainLegs = captainLegs;
    g.userData.captainPeg = captainLegs.peg;
    g.userData.captainFog = captainFog;
  }
'''
s = s[:i] + captain_mesh + s[j:]
print("ok: guardian mesh branch -> Captain")

# C. Intro card — the Captain named on his own card.
rep(
'''  guardian: { name: "THE KEEPER OF THE DEEP ROOM", epithet: "it has guarded the stone a long time — strike it down" },''',
'''  guardian: { name: "THE CAPTAIN", epithet: "the guardian of the Unexpected Hall — authority kept too long in the dark; strike at the Heart when it bares" }, // THE CAPTAIN (F-GAME-90 slice 2): the redesign renames him on his own card''',
"intro card")

# D. syncCaptain + roar wiring + call site.
rep(
"""function syncMonsterMeshes(dt) {""",
"""// THE CAPTAIN (F-GAME-90 slice 2, EE 1689): the guardian's redesign
// animation — lagged head, never-blinking eyes, the 3 s still phase
// with its closing grip and mouth-only breath fog, the peg's late
// strike, the mouth that opens only for the roar. All timing reads
// the pure helpers in world.js; the shipped fight wheel, accel
// ceilings and Heart gate are untouched — this is only how the mesh
// wears them. F-GAME-97 composition: syncCaptain writes ONLY the
// head group's local yaw, the fingers, the mouth and the fog — the
// stance lean/crouch/shift are applied by the caller's own block
// after heading yaw, exactly as shipped, and nothing here touches
// them. F-GAME-96 composition: nothing here writes mesh position
// offsets at all, so the recoil/flinch offsets stand untouched.
const captainRoarAt = new Map(); // monster id -> last roar (ms)
function syncCaptain(m, mesh, now, dt) {
  const u = mesh.userData;
  if (!u.captainHead) return;
  // The held low note: once, when the fight first takes him.
  const engagedNow = !!(m.engaged || m.aggro);
  if (engagedNow && !u.captainNoted) { u.captainNoted = true; sfx.captainHeldNote(); }
  // Head lag: the head wears the heading from CAPTAIN_HEAD_LAG_MS
  // ago while the body turns, then arrives all at once when the
  // body stops (captainHeadYaw). The eyes ride the head, so they
  // track the fox during phases when the body is committed
  // elsewhere — the head is simply the last thing to arrive.
  u.captainHeadingHist = u.captainHeadingHist || [];
  u.captainHeadingHist.push({ t: now, h: m.heading || 0 });
  while (u.captainHeadingHist.length > 2 && u.captainHeadingHist[1].t <= now - CAPTAIN_HEAD_LAG_MS) u.captainHeadingHist.shift();
  const curH = m.heading || 0;
  const bodyTurning = u.captainPrevHeading !== undefined && Math.abs(angleWrap(curH - u.captainPrevHeading)) > 1e-9;
  u.captainPrevHeading = curH;
  const headYaw = captainHeadYaw(curH, u.captainHeadingHist[0].h || 0, bodyTurning);
  u.captainHead.rotation.y = angleWrap(curH - headYaw);
  // He never blinks: the blink state is open at every time, worn
  // explicitly so no other system can close these eyes.
  const blink = captainBlinkState(now);
  if (u.captainEyes) {
    u.captainEyes.left.scale.y = blink.leftClosed ? 0.08 : 1;
    u.captainEyes.right.scale.y = blink.rightClosed ? 0.08 : 1;
  }
  // The face does not change at all when the Heart bares: the face
  // descriptor is the same for every heart state (captainFaceFor) —
  // syncGuardianHeart flares the chest; the face is not its to move.
  const face = captainFaceFor(!!(m.boss && m.boss.state === "exposed"));
  u.captainFace.userData.expression = face.expression;
  // The still phase: at each phase change (guardianPhase), a full
  // 3 s of stillness — breath audible once, grip closing on nothing
  // slowly, breath fog from the mouth only.
  const ph = guardianPhase(m);
  if (u.captainPhaseSeen !== undefined && ph !== u.captainPhaseSeen && ph > 0) {
    u.captainStillStart = now;
    sfx.captainBreath();
  }
  u.captainPhaseSeen = ph;
  const stillMs = u.captainStillStart === undefined ? null : now - u.captainStillStart;
  const still = captainStillActive(stillMs);
  const grip = still ? captainGripClose(stillMs) : 0;
  if (u.captainFingers) u.captainFingers.forEach((fgr) => { fgr.rotation.z = -grip * 1.15; }); // hands that can fully close, closing on nothing
  if (u.captainFog) {
    const fogT = still ? 0.05 + captainGripClose(stillMs) * 0.13 : 0;
    u.captainFog.material.opacity += (fogT - u.captainFog.material.opacity) * Math.min(1, dt * 3);
  }
  // The gait: legs swing on a gesture clock that freezes whole in
  // the still phase; the peg's strike sounds a sixteenth late when
  // a peg stride begins (the stride ledger is subspace's own).
  const p = monsterWorldPos(m);
  const moved = u.captainLastPos ? Math.hypot(p.x - u.captainLastPos.x, p.z - u.captainLastPos.z) : 0;
  u.captainLastPos = { x: p.x, z: p.z };
  u.captainGesture = whistlerGesturePhase(u.captainGesture || 0, !still && moved > 0.001, dt);
  const gp = u.captainGesture || 0;
  if (u.captainLegs) {
    u.captainLegs.whole.rotation.z = Math.sin(gp) * 0.38;
    u.captainLegs.peg.rotation.z = Math.sin(gp + Math.PI) * 0.3; // the peg swings shorter — the limp, visible
  }
  const stride = m._captainStride || 0;
  if (u.captainStrideSeen !== undefined && stride !== u.captainStrideSeen && captainStrideIsPeg(stride)) sfx.captainPegStrike();
  u.captainStrideSeen = stride;
  // The mouth opens only for the roar.
  const roarAt = captainRoarAt.get(m.id);
  const open = captainMouthOpen(roarAt === undefined ? null : now - roarAt);
  if (u.captainMouth) u.captainMouth.scale.y = 0.25 + open * 1.1;
  if (u.captainTeeth) u.captainTeeth.forEach((tth) => { tth.visible = open > 0; });
}

function syncMonsterMeshes(dt) {""", "syncCaptain")

rep(
"""      if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt);""",
"""      if (m.kind === "guardian") syncCaptain(m, mesh, now, dt); // THE CAPTAIN: head lag, still phase, grip, fog, peg, roar-mouth
      if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt);""", "syncCaptain call site")

# E. The roar event — the Captain's own roar + mouth window.
rep(
"""    if (ev.action === "roar") { sfx.monsterMorph(ev.kind); damagePopup("the Shadow roars — bolder now", "#ffb37f", ev.monsterId); continue; }""",
"""    if (ev.action === "roar") { if (ev.kind === "guardian") { captainRoarAt.set(ev.monsterId, performance.now()); sfx.captainRoar(); } else sfx.monsterMorph(ev.kind); damagePopup("the Shadow roars — bolder now", "#ffb37f", ev.monsterId); continue; } // THE CAPTAIN: his roar is his own (captainRoarHz) and opens his mouth (captainRoarAt)""",
"roar event")

p.write_text(s, encoding="utf-8")
print("game3.js written", len(s))
