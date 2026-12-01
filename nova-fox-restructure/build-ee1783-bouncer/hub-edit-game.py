#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1783/builds/demo177/game3.js"
s = p.read_text()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)

# A. monsterHurt — bouncer branch before undercut
rep('''    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.''',
    '''    } else if (kind === "bouncer") {
      // THE BOUNCER: a spring uncoiling wrong — a bright twang and a papery stripe-tear.
      this.tone(146, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -58 });
      this.noise({ peak: 0.21, decay: 0.2, freq: 720, type: "highpass" });
    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.''')
# A2. monsterMorph chains — bouncer tone 142 / noise 660
rep('kind === "flicker" ? 330 : 220', 'kind === "bouncer" ? 142 : kind === "flicker" ? 330 : 220')
rep('kind === "flicker" ? 1400 : 900', 'kind === "bouncer" ? 660 : kind === "flicker" ? 1400 : 900')
# B. sfx.bouncerSpring beside princeBranchSnap (before strikeKill)
rep('''  strikeKill() {''',
    '''  bouncerSpring() {
    // THE BOUNCER (F-GAME-90 §4 item 4, EE 1782): the spring of
    // him — a dry twang that arrives BEFORE the landing it belongs
    // to (syncBouncer fires it BOUNCER_SPRING_LEAD_MS early, the
    // world.js helpers keeping the time). Synthesized from this
    // same kit — no asset.
    if (!this.ctx || this.muted) return;
    this.stats.bouncerSprings = (this.stats.bouncerSprings || 0) + 1;
    this.tone(BOUNCER_SPRING_HZ, { type: "triangle", peak: BOUNCER_SPRING_GAIN, decay: 0.16, slide: -700 });
    this.noise({ peak: BOUNCER_SPRING_GAIN * 0.7, decay: 0.1, freq: 900, type: "bandpass" });
  },
  strikeKill() {''')
# C. eye color + intensity chains
rep('kind === "moss" ? 0x7fae5a', 'kind === "bouncer" ? 0xffa726 : kind === "moss" ? 0x7fae5a')
rep('kind === "moss" ? 1.25', 'kind === "bouncer" ? 1.35 : kind === "moss" ? 1.25')
# D. buildMonsterMesh bouncer branch — after the moss branch, before the EE 1023 materials comment
mesh = '''  if (kind === "bouncer") {
    // THE BOUNCER (F-GAME-90 §4 item 4, EE 1782): a NEW KIND — a
    // long, striped, spring-hindquartered figure after Shepard's
    // 1928 drawings in The House at Pooh Corner: a long low body,
    // hindquarters wound like springs that never compress, a long
    // tail in articulated segments, and stripes INDIVIDUALLY
    // modelled (one mesh each) so their spacing drift — x1.02 per
    // bounce, world.js — survives a screenshot. Ordinary monster
    // scale, the realm's palette worn dark. NO PointLight of its
    // own — the husk owns the low light.
    dark.color.set(0x1a0f06);
    body.scale.set(1.35, 0.78, 0.8);
    body.position.y = 0.82;
    const stripeMat = mat(0xd9822b, 0x3a1c04, 0.35); // the bouncer's stripes — amber against the dark
    const bouncerStripes = [];
    for (let i = 0; i < BOUNCER_STRIPE_COUNT; i++) {
      const stripe = new THREE.Mesh(new THREE.BoxGeometry(0.07, 0.86, 0.86), stripeMat);
      stripe.position.set(bouncerStripeOffsetAt(i, 0), 0.82, 0); // spacing at bounce zero; syncBouncer drifts it
      g.add(stripe);
      bouncerStripes.push(stripe);
    }
    // Hindquarters: two spring coils at the rear — torus stacks
    // that read as springs and never shorten (syncBouncer moves
    // the whole mesh on its arc; nothing here compresses).
    const springMat = mat(0x8a5a20, 0x241204, 0.3);
    const bouncerSprings = [];
    for (const sd of [-1, 1]) {
      const coil = new THREE.Group();
      for (let r = 0; r < 4; r++) {
        const ring = new THREE.Mesh(new THREE.TorusGeometry(0.16, 0.045, 8, 18), springMat);
        ring.rotation.x = Math.PI / 2;
        ring.position.y = 0.12 + r * 0.13;
        coil.add(ring);
      }
      coil.position.set(-0.52, 0, sd * 0.26);
      g.add(coil);
      bouncerSprings.push(coil);
    }
    // The tail: a long articulated chain of segments, each its
    // own mesh, lagging behind the bounce in syncBouncer.
    const tailMat = mat(0x120a04, 0x1c0e02, 0.25);
    const bouncerTail = [];
    for (let i = 0; i < 5; i++) {
      const seg = new THREE.Mesh(new THREE.BoxGeometry(0.3 - i * 0.03, 0.16 - i * 0.015, 0.16 - i * 0.015), i % 2 ? stripeMat : tailMat);
      seg.position.set(-0.85 - i * 0.26, 0.95 + Math.sin(i * 0.7) * 0.08, 0);
      g.add(seg);
      bouncerTail.push(seg);
    }
    // The head: long, low, ears up — a face with no pinned
    // measure (§3.6 pins none); the shared eye pair stands.
    const bouncerHead = new THREE.Group();
    const skull = new THREE.Mesh(new THREE.BoxGeometry(0.55, 0.4, 0.42), mat(0x241305, 0x140a02, 0.3));
    bouncerHead.add(skull);
    for (const sd of [-1, 1]) {
      const ear = new THREE.Mesh(new THREE.BoxGeometry(0.09, 0.3, 0.14), mat(0x1c0e04, 0x100802, 0.25));
      ear.position.set(-0.1, 0.32, sd * 0.14);
      bouncerHead.add(ear);
    }
    bouncerHead.position.set(0.85, 1.05, 0);
    g.add(bouncerHead);
    g.userData.bouncerStripes = bouncerStripes;
    g.userData.bouncerSprings = bouncerSprings;
    g.userData.bouncerTail = bouncerTail;
    g.userData.bouncerHead = bouncerHead;
  }
'''
rep('''  // EE 1023 (item 3): each material's true colors, kept so a struck''',
    mesh + '''  // EE 1023 (item 3): each material's true colors, kept so a struck''')
# E. MONSTER_INTROS — bouncer card after moss
rep('''lies there; break your line so its post is worthless, and strike on the spit beat, never on its opening guard" },''',
    '''lies there; break your line so its post is worthless, and strike on the spit beat, never on its opening guard" },
  bouncer: { name: "THE BOUNCER", epithet: "a glimmer that learned to bounce in Nova Prime — he hangs at the top of the bounce too long, lands without bending, and his spring sounds before he lands; strike on the hang, never on the rise" },''')
# F. introKindKey
rep('''  if (kind === "moss") return "moss"; // THE MOSS: its intro card fires under its own name''',
    '''  if (kind === "moss") return "moss"; // THE MOSS: its intro card fires under its own name
  if (kind === "bouncer") return "bouncer"; // THE BOUNCER: its intro card fires under its own name''')
# G. syncBouncer after syncPrince (anchor: syncMonsterMeshes opening)
sync = '''
// THE BOUNCER (F-GAME-90 §4 item 4, EE 1782): the new kind's
// animation — the bounce itself. A mesh-only Y arc on a 47-frame
// bounce clock (the world.js helpers keep the time): he rises,
// HANGS at the apex 350 ms too long, and falls — landing without
// compression (this sync never writes any scale: the spring never
// shortens). The stripe spacing drifts x1.02 per bounce off the
// same clock. The spring of him sounds 180 ms BEFORE the landing
// it belongs to, exactly once per bounce (the timestamp-Map gate,
// the longears idiom). This sync writes ONLY mesh.position.y (an
// offset added to the position the shared sync just set), the
// stripe meshes' local x, and the tail segments' local rotation —
// no movement, velocity, accel, position or fight code reads the
// arc, ever.
const bouncerSpringAt = new Map(); // monster id -> last bounce cycle whose spring sounded
function syncBouncer(m, mesh, now, dt) {
  const u = mesh.userData;
  const arc = bouncerArcAt(now);
  mesh.position.y += bouncerMeshYOffsetAt(now); // the arc: rise, hang, fall — view only
  if (u.bouncerStripes) {
    for (let i = 0; i < u.bouncerStripes.length; i++) {
      u.bouncerStripes[i].position.x = bouncerStripeOffsetAt(i, arc.cycle); // the count stands; the spacing drifts
    }
  }
  if (u.bouncerTail) {
    for (let i = 0; i < u.bouncerTail.length; i++) {
      u.bouncerTail[i].rotation.z = Math.sin(now / 300 - i * 0.8) * 0.18 * (arc.hanging ? 0.4 : 1); // the articulated tail lags the bounce, and stills on the hang
    }
  }
  const due = bouncerSpringDue(now, bouncerSpringAt.get(m.id));
  if (due >= 0) {
    bouncerSpringAt.set(m.id, due);
    sfx.bouncerSpring(); // 180 ms before the landing this bounce ends in
  }
}
'''
rep("\nfunction syncMonsterMeshes(dt) {", sync + "\nfunction syncMonsterMeshes(dt) {")
# H. dispatch in syncMonsterMeshes, beside syncPrince
rep('''      if (m.kind === "mesa") syncPrince(m, mesh, now, dt); // THE PRINCE: 12 deg/s head, doubled shine, off-sun shadow, blind-interval watch, once-only mis-panned snap''',
    '''      if (m.kind === "mesa") syncPrince(m, mesh, now, dt); // THE PRINCE: 12 deg/s head, doubled shine, off-sun shadow, blind-interval watch, once-only mis-panned snap
      if (m.kind === "bouncer") syncBouncer(m, mesh, now, dt); // THE BOUNCER: 47-frame bounce, 350 ms apex hang, drifting stripes, spring 180 ms early''')
# I. cuteMotion exemption for bouncer
rep('''      if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90)''',
    '''      if (m.kind !== "flicker" && m.kind !== "bouncer") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90) — THE BOUNCER is exempt too: his motion is the bounce itself, and a charm hop would double it''')
p.write_text(s)
print("game3.js edits OK")
