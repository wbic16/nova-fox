import pathlib
p = pathlib.Path.home() / "nf-build-ee1736/builds/demo169/game3.js"
s = p.read_text()

def rep(old, new, n=1):
    global s
    assert s.count(old) == n, f"anchor count {s.count(old)} != {n}: {old[:80]!r}"
    s = s.replace(old, new)

# 1) sfx: the two-tick voice, right after honeybearHum().
rep("""  strikeKill() {
    this.tone(520, { type: "square", peak: 0.22, decay: 0.5, slide: -380 });""",
"""  longearsTick() {
    // THE LONG-EARS (F-GAME-90 slice 4, EE 1731): nothing at range;
    // inside 6 cells (the sync gates on longearsTickAudible), a
    // very quiet ticking — two ticks, never three, at the ears'
    // lag interval: the tick offsets ARE the two ear lags
    // (longearsTickOffsetsMs, world.js: exactly two offsets).
    // Synthesized from this same kit — no asset.
    if (!this.ctx || this.muted) return;
    this.stats.longearsTicks = (this.stats.longearsTicks || 0) + 1;
    const offsets = longearsTickOffsetsMs();
    for (let i = 0; i < offsets.length; i++) {
      this.tone(LONGEARS_TICK_HZ, { type: "sine", peak: LONGEARS_TICK_GAIN, decay: 0.07, delay: offsets[i] / 1000 });
    }
  },
  strikeKill() {
    this.tone(520, { type: "square", peak: 0.22, decay: 0.5, slide: -380 });""")

# 2) The pillar mesh branch gains the Long-Ears (base stands).
rep("""    const plinth = new THREE.Mesh(new THREE.BoxGeometry(1.1, 0.16, 1.1), legMat);
    plinth.position.y = 0.08;
    g.add(plinth);
  }""",
"""    const plinth = new THREE.Mesh(new THREE.BoxGeometry(1.1, 0.16, 1.1), legMat);
    plinth.position.y = 0.08;
    g.add(plinth);
    // THE LONG-EARS (F-GAME-90 slice 4, EE 1731): the pillar
    // redesigned per MONSTER-REDESIGN-UNCANNY §3.4 — Oswald's long
    // ears at pillar height: two black columns above a white face.
    // The monument base above stands (column, capital, plinth);
    // what is added is the face the monument turns out to have,
    // and the ears. From across the realm the player reads a
    // monument; closer, the monument has a face.
    // The face is lit as if by a source that is not in the realm:
    // its materials are built directly, NOT via mat() — they never
    // enter the glimpse fade's list, and no light of its own is
    // added (the pillar owns none); the sync drives their opacity
    // from the body's presence (longearsFaceOpacity).
    const longearsFaceMats = [];
    const leFaceMat = (color, emissive, ei) => {
      const mm = new THREE.MeshLambertMaterial({ color, emissive, emissiveIntensity: ei, transparent: true, opacity: 0 });
      longearsFaceMats.push(mm);
      return mm;
    };
    const faceG = new THREE.Group();
    faceG.position.set(0.42, 1.52, 0);
    const face = new THREE.Mesh(new THREE.SphereGeometry(LONGEARS_FACE_D / 2, 14, 12), leFaceMat(0xf2ede2, 0xbfb49a, 0.85)); // the white 1928 face
    face.scale.set(0.55, 1.05, 0.92);
    faceG.add(face);
    // Eyes: two vertical ovals. Each wears a lid built from its
    // close direction (world.js names them): the LEFT eye's lid is
    // anchored at the eye's top and grows DOWNWARD (top-down); the
    // RIGHT eye's lid is anchored at the bottom and grows UPWARD
    // (bottom-up). The sync scales the lids from longearsEyeClose.
    const longearsEyes = {};
    const longearsEyeLids = {};
    for (const sd of [-1, 1]) {
      const eyeG = new THREE.Group();
      eyeG.position.set(0.16, 0.05, sd * 0.13);
      const oval = new THREE.Mesh(new THREE.SphereGeometry(0.055, 8, 10), leFaceMat(0x0a0a0c, 0x000000, 0));
      oval.scale.set(0.55, 1.6, 0.9); // a vertical oval
      eyeG.add(oval);
      const lidGeo = new THREE.BoxGeometry(0.03, 0.18, 0.11);
      if (sd > 0) lidGeo.translate(0, -0.09, 0); else lidGeo.translate(0, 0.09, 0); // left lid hangs from the top; right lid stands on the bottom
      const lid = new THREE.Mesh(lidGeo, leFaceMat(0xf2ede2, 0xbfb49a, 0.85));
      lid.position.set(0.02, sd > 0 ? 0.09 : -0.09, 0);
      lid.scale.y = 0.001;
      eyeG.add(lid);
      faceG.add(eyeG);
      if (sd > 0) { longearsEyes.left = eyeG; longearsEyeLids.left = lid; }
      else { longearsEyes.right = eyeG; longearsEyeLids.right = lid; }
    }
    g.add(faceG);
    // The ears: two black columns, each on its own pivot at the
    // head's top, so the sync can turn them independently (one
    // tracks the fox, one tracks behind the fox, each at its own
    // lag). At each ear's base, a seam where ear meets head,
    // worried smooth — a smooth ring, handled for a hundred years.
    const longearsEars = {};
    for (const sd of [-1, 1]) {
      const earG = new THREE.Group();
      earG.position.set(0, 1.66, sd * 0.24);
      const seam = new THREE.Mesh(new THREE.TorusGeometry(0.11, 0.022, 6, 14), mat(0x2c2620, 0x141008, 0.3)); // the seam where ear meets head, worried smooth
      seam.rotation.x = Math.PI / 2;
      earG.add(seam);
      const earGeo = new THREE.BoxGeometry(0.17, LONGEARS_EAR_H, 0.17);
      earGeo.translate(0, LONGEARS_EAR_H / 2, 0);
      const ear = new THREE.Mesh(earGeo, mat(0x060608, 0x000000, 0)); // a black ear column
      earG.add(ear);
      const tip = new THREE.Mesh(new THREE.SphereGeometry(0.085, 8, 8), mat(0x060608, 0x000000, 0));
      tip.position.set(0.05, LONGEARS_EAR_H, 0);
      earG.add(tip);
      g.add(earG);
      if (sd > 0) longearsEars.fox = earG; else longearsEars.behind = earG;
    }
    g.userData.longearsFace = faceG;
    g.userData.longearsFaceMats = longearsFaceMats;
    g.userData.longearsEyes = longearsEyes;
    g.userData.longearsEyeLids = longearsEyeLids;
    g.userData.longearsEars = longearsEars;
  }""")

# 3) Intro card: renamed on its own card, teaching addition as epithet.
rep('  pillar: { name: "THE PILLAR", epithet: "a glimmer that learned the ni-knight — it does not chase you, it takes its post on the way you are going and stands in plain view among the pillars; break your line so its post is worthless, and strike on the lunge or the spit, never on its opening guard" },',
    '  pillar: { name: "THE LONG-EARS", epithet: "the pillar of ni-knight, kept too long in the dark — stillness is a posture, not an absence; it does not chase you, it takes its post on the way you are going and stands in plain view among the pillars; break your line so its post is worthless, and strike on the lunge or the spit, never on its opening guard" }, // THE LONG-EARS (F-GAME-90 slice 4): the redesign renames him on his own card')

# 4) syncLongEars, after syncHoneybear (anchored on its closing + syncMonsterMeshes header).
rep("""function syncMonsterMeshes(dt) {
  clearOrphanPopup(); // F-GROK-9 (d): no status word outlives its creature""",
"""// THE LONG-EARS (F-GAME-90 slice 4, EE 1731): the pillar's
// redesign animation — two ears turning independently, each
// wearing its target's yaw from its own lag ago; the white face
// lit from outside the realm; the eyes closing top-down on the
// left and bottom-up on the right; and the quiet two-tick voice
// inside 6 cells. The body itself is pillar-still: this sync
// writes ONLY the ear pivots' local yaw, the eye lids' scale and
// the face materials' opacity — never the mesh's position,
// rotation or scale — so the shipped stance (F-GAME-97) and the
// recoil/flinch offsets (F-GAME-96) stand exactly as shipped for
// the pillar, with nothing of the Long-Ears' to compose against
// them. His motion is subspace's binary stride (world.js); the
// mesh only ever stands where that motion put the body.
const longearsTickAt = new Map(); // monster id -> last ticking (ms)
function syncLongEars(m, mesh, now, dt) {
  const u = mesh.userData;
  if (!u.longearsEars) return;
  // The off-realm face light: solid whenever the body is present.
  const faceOp = longearsFaceOpacity(u.opacity || 0);
  if (u.longearsFaceMats) u.longearsFaceMats.forEach((mt) => { mt.opacity = faceOp; });
  // The ears: sample the two targets' yaws every frame — one ear
  // on the fox, one on the point BEHIND the fox (on his facing
  // line, LONGEARS_BEHIND_CELLS behind him) — and wear each
  // target's yaw from its own lag ago (the fox ear 0.3 s, the
  // behind ear 0.9 s: longearsLaggedYaw over the histories).
  const p = monsterWorldPos(m);
  const fx = state.pos.x, fz = state.pos.z;
  const fwdX = -Math.sin(state.yaw), fwdZ = -Math.cos(state.yaw);
  const behind = longearsBehindPoint({ x: fx, z: fz }, { x: fwdX, z: fwdZ }, LONGEARS_BEHIND_CELLS * 2);
  const yawFox = Math.atan2(fz - p.z, fx - p.x);
  const yawBehind = Math.atan2(behind.z - p.z, behind.x - p.x);
  u.longearsFoxHist = u.longearsFoxHist || [];
  u.longearsBehindHist = u.longearsBehindHist || [];
  u.longearsFoxHist.push({ t: now, yaw: yawFox });
  u.longearsBehindHist.push({ t: now, yaw: yawBehind });
  for (const hist of [u.longearsFoxHist, u.longearsBehindHist]) {
    while (hist.length > 2 && hist[1].t <= now - (LONGEARS_EAR_BEHIND_LAG_MS + 300)) hist.shift();
  }
  const bodyYaw = m.heading || 0;
  const yF = longearsLaggedYaw(u.longearsFoxHist, now, LONGEARS_EAR_FOX_LAG_MS);
  const yB = longearsLaggedYaw(u.longearsBehindHist, now, LONGEARS_EAR_BEHIND_LAG_MS);
  if (yF !== null && u.longearsEars.fox) u.longearsEars.fox.rotation.y = angleWrap(bodyYaw - yF);
  if (yB !== null && u.longearsEars.behind) u.longearsEars.behind.rotation.y = angleWrap(bodyYaw - yB);
  // The eyes close: left top-down, right bottom-up — the lids
  // were built from those directions; this wears the close.
  const close = longearsEyeClose(now);
  if (u.longearsEyeLids) {
    u.longearsEyeLids.left.scale.y = Math.max(0.001, close.left);
    u.longearsEyeLids.right.scale.y = Math.max(0.001, close.right);
  }
  // The voice: nothing at range — inside 6 cells only, on its
  // own slow cycle, two ticks and never a third.
  const distCells = Math.hypot(fx - p.x, fz - p.z) / 2;
  if (longearsTickAudible(distCells) && now - (longearsTickAt.get(m.id) || -Infinity) > LONGEARS_TICK_CYCLE_MS) {
    longearsTickAt.set(m.id, now);
    sfx.longearsTick();
  }
}

function syncMonsterMeshes(dt) {
  clearOrphanPopup(); // F-GROK-9 (d): no status word outlives its creature""")

# 5) Call site + cuteMotion exemption (the body is pillar-still).
rep('      if (m.kind === "surface") syncHoneybear(m, mesh, now, dt); // THE HONEYBEAR: solid head, tilt, stitch eye, gaze, belly breath, hitch',
    '      if (m.kind === "surface") syncHoneybear(m, mesh, now, dt); // THE HONEYBEAR: solid head, tilt, stitch eye, gaze, belly breath, hitch\n'
    '      if (m.kind === "pillar") syncLongEars(m, mesh, now, dt); // THE LONG-EARS: independent lagged ears, asymmetric eye closes, off-realm face, two-tick voice')
rep('      if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90)',
    '      if (m.kind !== "flicker" && m.kind !== "pillar") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90) // THE LONG-EARS is exempt the same way: his body is pillar-still, only the ears and the eyes move (F-GAME-90 slice 4)')

p.write_text(s)
print("game3.js edited OK", len(s))
