import pathlib
p=pathlib.Path("builds/demo173/game3.js")
s=p.read_text()
def rep(old,new,n=1):
    global s
    assert s.count(old)==n, f"anchor {s.count(old)}!={n}: {old[:90]!r}"
    s=s.replace(old,new,1)

# 1) sfx princeBranchSnap before strikeKill
rep("""  strikeKill() {
    this.tone(520, { type: "square", peak: 0.22, decay: 0.5, slide: -380 });""",
"""  princeBranchSnap(trueBearingDeg) {
    // THE PRINCE (F-GAME-90 slice 5, EE 1760): a single branch-snap,
    // once, from the wrong direction — the pan disagrees with his
    // position by ~40 degrees (princeBranchSnapPanDeg, world.js).
    // The sync is the once-only gate (princeBranchSnapShouldFire);
    // this voice sounds the snap at the panned bearing.
    if (!this.ctx || this.muted) return;
    this.stats.princeBranchSnaps = (this.stats.princeBranchSnaps || 0) + 1;
    const panDeg = princeBranchSnapPanDeg(trueBearingDeg || 0);
    const pan = Math.max(-1, Math.min(1, Math.sin(panDeg * Math.PI / 180)));
    if (this.ctx.createStereoPanner) {
      const t = this.ctx.currentTime;
      const len = Math.max(1, 0.12 * this.ctx.sampleRate);
      const buf = this.ctx.createBuffer(1, len, this.ctx.sampleRate);
      const d = buf.getChannelData(0);
      for (let i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / len);
      const src = this.ctx.createBufferSource(); src.buffer = buf;
      const f = this.ctx.createBiquadFilter(); f.type = "bandpass"; f.frequency.value = PRINCE_BRANCH_SNAP_HZ;
      const g = this.ctx.createGain(); g.gain.value = PRINCE_BRANCH_SNAP_GAIN;
      const pn = this.ctx.createStereoPanner(); pn.pan.value = pan; // panned ~40 degrees off his true position
      src.connect(f); f.connect(g); g.connect(pn); pn.connect(this.master);
      src.start(t);
    } else {
      this.noise({ peak: PRINCE_BRANCH_SNAP_GAIN, decay: 0.08, freq: PRINCE_BRANCH_SNAP_HZ, type: "bandpass" });
    }
  },
  strikeKill() {
    this.tone(520, { type: "square", peak: 0.22, decay: 0.5, slide: -380 });""")

# 2) mesa mesh branch: add Prince stag parts after cap slabs loop
rep("""      slab.position.set(0, 0.9 + i * 0.05, 0);
      g.add(slab);
    });
  }""",
"""      slab.position.set(0, 0.9 + i * 0.05, 0);
      g.add(slab);
    });
    // THE PRINCE (F-GAME-90 slice 5, EE 1760): the mesa redesigned
    // per MONSTER-REDESIGN-UNCANNY §3.5 — Salten's stag on the high
    // flat ground. The mesa body above stands; what is added is the
    // stag who wears it: a head group (syncPrince turns it at the
    // constant 12 degrees/s), individually modelled antler points
    // (left exactly one more than right, left odd — the count must
    // survive a screenshot), ears that flick half a second late,
    // deer eyes with the shine doubled (two specular points per
    // eye), a shadow cast 10 degrees off the realm sun, and a
    // breath plane that shows only in cold realms.
    const princeHead = new THREE.Group();
    princeHead.position.set(0.72, 1.28, 0);
    const princeHeadMesh = new THREE.Mesh(new THREE.BoxGeometry(0.52, 0.42, 0.38), mat(0x2a1e10, 0x140c04, 0.3)); // the stag's head
    princeHead.add(princeHeadMesh);
    const princeAntlers = { left: [], right: [] };
    for (const sd of [-1, 1]) {
      const side = sd > 0 ? "left" : "right";
      const beam = new THREE.Mesh(new THREE.BoxGeometry(0.05, 0.62, 0.05), mat(0xd8cbb0, 0x2a2114, 0.2)); // an antler beam
      beam.position.set(-0.08, 0.48, sd * 0.14);
      beam.rotation.z = -0.25;
      princeHead.add(beam);
      const n = princeAntlerPoints(side); // individually modelled antler points
      for (let i = 0; i < n; i++) {
        const pt = new THREE.Mesh(new THREE.BoxGeometry(0.035, 0.2, 0.035), mat(0xe2d6ba, 0x2a2114, 0.2)); // an individual antler point
        pt.position.set(-0.08 - i * 0.045, 0.62 + (i % 3) * 0.09, sd * (0.14 + i * 0.028));
        pt.rotation.z = -0.5 + i * 0.12;
        princeHead.add(pt);
        princeAntlers[side].push(pt);
      }
    }
    const princeEars = {};
    for (const sd of [-1, 1]) {
      const ear = new THREE.Mesh(new THREE.BoxGeometry(0.1, 0.26, 0.16), mat(0x241a0e, 0x100a02, 0.2)); // a deer ear, flicked by syncPrince
      ear.position.set(-0.12, 0.3, sd * 0.3);
      princeHead.add(ear);
      if (sd > 0) princeEars.left = ear; else princeEars.right = ear;
    }
    const princeSpeculars = [];
    for (const sd of [-1, 1]) {
      for (let k = 0; k < PRINCE_SPECULAR_PER_EYE; k++) { // two specular points per eye
        const spec = new THREE.Mesh(new THREE.BoxGeometry(0.025, 0.025, 0.025), mat(0xffffff, 0xffffff, 1.6)); // a specular point
        spec.position.set(0.27, 0.06 + k * 0.05, sd * 0.11 + (k ? 0.02 : -0.02));
        princeHead.add(spec);
        princeSpeculars.push(spec);
      }
    }
    const princeBreath = new THREE.Mesh(new THREE.BoxGeometry(0.06, 0.12, 0.18), mat(0xdff2ff, 0x9fc8e8, 0.25)); // breath, visible in cold realms only (syncPrince)
    princeBreath.position.set(0.34, -0.08, 0);
    princeBreath.visible = false;
    princeHead.add(princeBreath);
    g.add(princeHead);
    // His shadow: a dark cast shape laid 10 degrees off the realm
    // sun (princeShadowAzimuthDeg, world.js) — the shadow disagrees
    // with every other shadow in the realm by that offset.
    const princeShadow = new THREE.Mesh(new THREE.BoxGeometry(1.7, 0.03, 1.15), mat(0x060402, 0x000000, 0)); // the Prince's shadow, cast off the realm sun
    princeShadow.position.set(0.35, 0.04, 0.35);
    princeShadow.rotation.y = -PRINCE_SHADOW_SUN_OFFSET_DEG * Math.PI / 180;
    g.add(princeShadow);
    g.userData.princeHead = princeHead;
    g.userData.princeAntlers = princeAntlers;
    g.userData.princeEars = princeEars;
    g.userData.princeSpeculars = princeSpeculars;
    g.userData.princeShadow = princeShadow;
    g.userData.princeBreath = princeBreath;
  }""")

# 3) syncPrince before syncMonsterMeshes definition
rep("""function syncMonsterMeshes(dt) {""",
"""// THE PRINCE (F-GAME-90 slice 5, EE 1760): the mesa's redesign
// animation — the head facing the fox at a constant 12 degrees/s
// at any distance, the ears flicking 0.5 s after their causing
// sound, the breath visible in cold realms only at 0.8x resting,
// the shadow 10 degrees off the realm sun, and the single
// branch-snap, once, panned ~40 degrees off his true position.
// This sync writes ONLY the head group's local yaw, the ears'
// local rotation, the breath's visibility/scale and the shadow's
// yaw — never the mesh's position, so the shipped stance
// (F-GAME-97) and recoil/flinch offsets (F-GAME-96) stand exactly
// as shipped for the mesa. His repositioning is world's decision
// (princeRepositionAllowed), never a mesh movement.
const princeSnapAt = new Map(); // monster id -> snap time (ms)
function syncPrince(m, mesh, now, dt) {
  const u = mesh.userData;
  if (!u.princeHead) return;
  const p = monsterWorldPos(m);
  const targetYaw = Math.atan2(state.pos.z - p.z, state.pos.x - p.x);
  const cur = u.princeHeadYaw === undefined ? targetYaw : u.princeHeadYaw;
  u.princeHeadYaw = princeHeadYaw(cur, targetYaw, dt); // constant 12 degrees/s at any distance
  u.princeHead.rotation.y = angleWrap((m.heading || 0) - u.princeHeadYaw);
  // The shadow wears the offset every frame: its yaw is the realm
  // sun's azimuth plus the Prince's 10 degrees (world.js helper).
  if (u.princeShadow) u.princeShadow.rotation.y = -(princeShadowAzimuthDeg(state.realm) - sunDirFor(state.realm).azimuthDeg) * Math.PI / 180;
  // Sound ledger: any strike/spit sound from this thing is a
  // causing sound; the ears flick 0.5 s after it, never at it.
  const snd = m._lastSoundAt || 0;
  if (snd && snd !== u.princeSoundSeen) { u.princeSoundSeen = snd; u.princeEarFlickAt = princeEarFlickAt(snd); }
  const flick = princeEarFlickDue(u.princeSoundSeen === undefined ? null : u.princeSoundSeen, now) && now - (u.princeEarFlickAt || 0) < 220;
  if (u.princeEars) { const f = flick ? 0.55 : 0; u.princeEars.left.rotation.x = f; u.princeEars.right.rotation.x = f; }
  // Breath: cold realms only, at 0.8x the resting rate.
  if (u.princeBreath) {
    const vis = princeBreathVisible(state.realm);
    u.princeBreath.visible = vis;
    if (vis) { const bs = princeBreathScale(state.realm, now); u.princeBreath.scale.set(bs, bs, bs); }
  }
  // The branch-snap: exactly once per Prince, on first engagement.
  if ((m.engaged || m.aggro) && princeBranchSnapShouldFire(m)) {
    princeMarkBranchSnapFired(m);
    princeSnapAt.set(m.id, now);
    const bearingDeg = Math.atan2(state.pos.z - p.z, state.pos.x - p.x) * 180 / Math.PI;
    sfx.princeBranchSnap(bearingDeg);
  }
}

function syncMonsterMeshes(dt) {""")

# 4) call site beside other syncs (the second occurrence block)
rep("""      if (m.kind === "pillar") syncLongEars(m, mesh, now, dt); // THE LONG-EARS: independent lagged ears, asymmetric eye closes, off-realm face, two-tick voice""",
"""      if (m.kind === "pillar") syncLongEars(m, mesh, now, dt); // THE LONG-EARS: independent lagged ears, asymmetric eye closes, off-realm face, two-tick voice
      if (m.kind === "mesa") syncPrince(m, mesh, now, dt); // THE PRINCE: 12 deg/s head, doubled shine, off-sun shadow, blind-interval watch, once-only mis-panned snap""")

# 5) intro card rename
rep("""  mesa: { name: "THE MESA", epithet: "a glimmer that learned the logos — a table of gold sandstone that shows itself one phase in three and is thinner than it looks; hold the ten-pace band where its spit cannot reach, let it close, and finish it in two strikes on its lunge" },""",
"""  mesa: { name: "THE PRINCE", epithet: "the mesa, kept too long in the dark — some things are not hunting you; they are watching you, which is different, and worse; hold the ten-pace band where its spit cannot reach, and finish it in two strikes on its lunge" }, // THE PRINCE (F-GAME-90 slice 5): the redesign renames him on his own card""")

p.write_text(s)
print("game ok", len(s))
