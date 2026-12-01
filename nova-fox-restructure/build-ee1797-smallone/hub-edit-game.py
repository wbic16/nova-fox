#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1797/builds/demo179/game3.js"
s = p.read_text()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)

# A. monsterHurt — smallone branch after the bouncer branch
rep('''    } else if (kind === "bouncer") {
      // THE BOUNCER: a spring uncoiling wrong — a bright twang and a papery stripe-tear.
      this.tone(146, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -58 });
      this.noise({ peak: 0.21, decay: 0.2, freq: 720, type: "highpass" });
    } else if (kind === "undercut") {''',
    '''    } else if (kind === "bouncer") {
      // THE BOUNCER: a spring uncoiling wrong — a bright twang and a papery stripe-tear.
      this.tone(146, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -58 });
      this.noise({ peak: 0.21, decay: 0.2, freq: 720, type: "highpass" });
    } else if (kind === "smallone") {
      // THE SMALL ONE: a small startled yip — high, brief, and cut off before it becomes anything like a word.
      this.tone(640, { type: "sine", peak: 0.14, decay: 0.09, slide: -180 });
      this.noise({ peak: 0.12, decay: 0.07, freq: 1800, type: "highpass" });
    } else if (kind === "undercut") {''')
# B. monsterMorph entries
rep('kind === "bouncer" ? 142 : kind === "flicker" ? 330 : 220',
    'kind === "bouncer" ? 142 : kind === "smallone" ? 150 : kind === "flicker" ? 330 : 220')
rep('kind === "bouncer" ? 660 : kind === "flicker" ? 1400 : 900',
    'kind === "bouncer" ? 660 : kind === "smallone" ? 700 : kind === "flicker" ? 1400 : 900')
# C. the bespoke voice, beside bouncerSpring
rep('''    this.tone(BOUNCER_SPRING_HZ, { type: "triangle", peak: BOUNCER_SPRING_GAIN, decay: 0.16, slide: -700 });
    this.noise({ peak: BOUNCER_SPRING_GAIN * 0.7, decay: 0.1, freq: 900, type: "bandpass" });
  },''',
    '''    this.tone(BOUNCER_SPRING_HZ, { type: "triangle", peak: BOUNCER_SPRING_GAIN, decay: 0.16, slide: -700 });
    this.noise({ peak: BOUNCER_SPRING_GAIN * 0.7, decay: 0.1, freq: 900, type: "bandpass" });
  },
  smallOneVoice() {
    // THE SMALL ONE (F-GAME-90 §4 item 4, EE 1795-1796): a small
    // voice-shaped noise — two formant-like blips that rise as if
    // a word were starting and stop before it resolves into one.
    // Fired from syncSmallOne on the flinch, exactly once per
    // startle (the timestamp-Map gate). Synthesized from this
    // same kit — no asset, and never a word.
    if (!this.ctx || this.muted) return;
    this.stats.smallOneVoices = (this.stats.smallOneVoices || 0) + 1;
    this.tone(SMALLONE_VOICE_HZ, { type: "sine", peak: SMALLONE_VOICE_GAIN, decay: SMALLONE_VOICE_MS / 1000, slide: 120 });
    this.tone(SMALLONE_VOICE_HZ2, { type: "sine", peak: SMALLONE_VOICE_GAIN * 0.7, decay: SMALLONE_VOICE_MS / 2000, slide: -80 });
    this.noise({ peak: SMALLONE_VOICE_GAIN * 0.5, decay: 0.05, freq: 1500, type: "bandpass" });
  },''')
# D. mesh branch, after the bouncer branch
rep('''    g.userData.bouncerHead = bouncerHead;
  }''',
    '''    g.userData.bouncerHead = bouncerHead;
  }
  if (kind === "smallone") {
    // THE SMALL ONE (F-GAME-90 §4 item 4, EE 1795-1796): a NEW
    // KIND — a very small figure after Shepard's 1926 drawings:
    // the smallest body in the cast (group scale
    // SMALLONE_BODY_SCALE 0.6, world.js — the shared sync's scale
    // ternary carries the same constant, so he stands small in
    // the live view too) and ears that are the drawing's largest
    // note, worn at +25% (SMALLONE_EAR_SCALE). His ears never
    // move — no flick, no lag; his only motion is the flinch
    // (syncSmallOne). NO PointLight of its own — the husk owns
    // the low light.
    g.scale.setScalar(SMALLONE_BODY_SCALE);
    dark.color.set(0x140b12);
    body.scale.set(0.72, 0.62, 0.62);
    body.position.y = 0.55;
    const smallOneHead = new THREE.Group();
    const skull = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.34, 0.36), mat(0x2a1622, 0x180a12, 0.3));
    smallOneHead.add(skull);
    const smallOneEars = [];
    for (const sd of [-1, 1]) {
      const ear = new THREE.Mesh(new THREE.BoxGeometry(0.1, 0.34 * SMALLONE_EAR_SCALE, 0.15), mat(0x241019, 0x12060c, 0.25));
      ear.position.set(-0.08, 0.3, sd * 0.13);
      smallOneHead.add(ear);
      smallOneEars.push(ear);
    }
    smallOneHead.position.set(0.5, 0.78, 0);
    g.add(smallOneHead);
    g.userData.smallOneHead = smallOneHead;
    g.userData.smallOneEars = smallOneEars;
  }''')
# E. live scale ternary — he stands at 0.6 in the shared sync too (the flicker 0.8 precedent)
rep('const s = (m.kind === "guardian" ? 1.7 : m.kind === "husk" ? 1.3 : m.kind === "flicker" ? 0.8 : m.kind === "bracehold" ? 1.1 : 1) *',
    'const s = (m.kind === "guardian" ? 1.7 : m.kind === "husk" ? 1.3 : m.kind === "flicker" ? 0.8 : m.kind === "bracehold" ? 1.1 : m.kind === "smallone" ? SMALLONE_BODY_SCALE : 1) * // THE SMALL ONE stands at 0.6 — very small, in the live view as in the mesh')
# F. intro card + introKindKey branch
rep('''  bouncer: { name: "THE BOUNCER", epithet: "a glimmer that learned to bounce in Nova Prime — he hangs at the top of the bounce too long, lands without bending, and his spring sounds before he lands; strike on the hang, never on the rise" },
};''',
    '''  bouncer: { name: "THE BOUNCER", epithet: "a glimmer that learned to bounce in Nova Prime — he hangs at the top of the bounce too long, lands without bending, and his spring sounds before he lands; strike on the hang, never on the rise" },
  smallone: { name: "THE SMALL ONE", epithet: "a glimmer that stayed small in Nova Prime — very small, very fast, and not a threat: he flinches before your blow lands, as if he heard it first, and his voice never becomes a word; not everything in subspace is a threat — the fight verbs are a choice, and the book remembers" },
};''')
rep('''  if (kind === "bouncer") return "bouncer"; // THE BOUNCER: its intro card fires under its own name''',
    '''  if (kind === "bouncer") return "bouncer"; // THE BOUNCER: its intro card fires under its own name
  if (kind === "smallone") return "smallone"; // THE SMALL ONE: its intro card fires under its own name''')
# G. cuteMotion exemption (inside cuteMotion, the pillar/bouncer idiom)
rep('''  if (m.kind === "bouncer") return; // THE BOUNCER (F-GAME-90 §4 item 4): no charm motion — his motion is the bounce itself (syncBouncer), and a charm hop or twirl would double it''',
    '''  if (m.kind === "bouncer") return; // THE BOUNCER (F-GAME-90 §4 item 4): no charm motion — his motion is the bounce itself (syncBouncer), and a charm hop or twirl would double it
  if (m.kind === "smallone") return; // THE SMALL ONE (F-GAME-90 §4 item 4): no charm motion — the neighbour hop writes mesh.position.y and would double his flinch dip; his motion is the startle alone''')
# H. syncSmallOne + its Maps, before syncMonsterMeshes (the bouncer placement idiom)
sync = '''
// THE SMALL ONE (F-GAME-90 §4 item 4, EE 1795-1796 design): the
// new kind's animation — the flinch. He startles BEFORE the fox's
// blow lands, as if he heard it first: the -120 ms is a fiction
// of perception, not of the clock (route (a)) — the blow lands
// synchronously, so tryStrike/applyStrikeHit write his swing
// timestamp at the swing's start, and this sync poses the
// full-body startle across the 120 ms window the swing arc
// (state.swingT) travels before its perceived contact: a
// crouch-dip and a backward lean on the mesh, peaking
// mid-window. The pose is mesh-only — it writes mesh.rotation.x
// and a mesh.position.y offset, nothing else; no fight or
// movement state reads it, and no blow is gated, bonused or
// refused by it. His voice sounds on the startle, exactly once
// per flinch (the timestamp-Map gate, the bouncer idiom).
const smallOneFlinchAt = new Map(); // monster id -> swing-start timestamp (ms) of the swing aimed at him
const smallOneVoicedAt = new Map(); // monster id -> swing timestamp whose startle already sounded
function syncSmallOne(m, mesh, now, dt) {
  const ts = smallOneFlinchAt.get(m.id);
  const pose = ts === undefined ? { active: false, k: 0 } : smallOneFlinchPoseAt(now - ts);
  mesh.rotation.x = pose.active ? -0.38 * pose.k : 0; // the startle leans him back, whole-body
  if (pose.active) {
    mesh.position.y -= 0.14 * pose.k; // and dips him — a crouch, not a step: his place in the world never moves
    if (smallOneVoicedAt.get(m.id) !== ts) {
      smallOneVoicedAt.set(m.id, ts);
      sfx.smallOneVoice(); // the voice-shaped noise, exactly once per startle
    }
  }
}
'''
rep("\nfunction syncMonsterMeshes(dt) {", sync + "\nfunction syncMonsterMeshes(dt) {")
# I. dispatch in syncMonsterMeshes, beside syncBouncer
rep('''      if (m.kind === "bouncer") syncBouncer(m, mesh, now, dt); // THE BOUNCER: 47-frame bounce, 350 ms apex hang, drifting stripes, spring 180 ms early''',
    '''      if (m.kind === "bouncer") syncBouncer(m, mesh, now, dt); // THE BOUNCER: 47-frame bounce, 350 ms apex hang, drifting stripes, spring 180 ms early
      if (m.kind === "smallone") syncSmallOne(m, mesh, now, dt); // THE SMALL ONE: the 120 ms swing-keyed startle, posed mesh-only, voice once per flinch''')
# J. flinch timestamp writes — the swing's start, this kind only
rep('''function applyStrikeHit(m, landed) {
  let killed = false;''',
    '''function applyStrikeHit(m, landed) {
  if (m.kind === "smallone") smallOneFlinchAt.set(m.id, performance.now()); // THE SMALL ONE: the dash's swing start — his startle keys to it exactly as a held strike's does
  let killed = false;''')
rep('''  const best = strikeTarget();
  if (!best) return false;''',
    '''  const best = strikeTarget();
  if (best && best.kind === "smallone") smallOneFlinchAt.set(best.id, performance.now()); // THE SMALL ONE: the startle is keyed to this swing's start (the showSwing() moment above) — he flinches across the swing's own window, before its perceived contact
  if (!best) return false;''')
p.write_text(s)
print("game3.js edits OK")
