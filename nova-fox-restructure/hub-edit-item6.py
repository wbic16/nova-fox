#!/usr/bin/env python3
import pathlib, sys
D = pathlib.Path.home() / "nf-item6/builds/demo67"

def edit(name, pairs):
    p = D / name
    t = p.read_text(encoding="utf-8")
    for old, new in pairs:
        n = t.count(old)
        assert n == 1, f"{name}: expected 1 occurrence, found {n}: {old[:90]!r}"
        t = t.replace(old, new)
    p.write_text(t, encoding="utf-8")
    print(f"{name}: {len(pairs)} edits ok")

edit("world.js", [
# 1. _createScroll: Ashfall 1-in-4 husk choice
("""      this.spawnMonster(realmId, gx, gy, "surface");""",
 """      // Item #6 (THE CINDER HUSK): an Ashfall scroll that would rise
      // a surface thing rises a husk instead when the scroll's own
      // hash says so (one in four — see huskRises).
      const riseKind = realmId === "ashfall" && huskRises(r.seed, sx, sy)
        ? "husk" : "surface";
      this.spawnMonster(realmId, gx, gy, riseKind);"""),
# 2. tick: husk is deaf — the snare field never applies to it
("""      const snared = (m.snareTicks || 0) > 0;""",
 """      const snared = m.kind !== "husk" && (m.snareTicks || 0) > 0; // Item #6: the husk is deaf — a stamped snare field never slows it"""),
# 3. tick: husk engages like a surface thing (it stays shown)
("""      if (m.kind === "surface" && !m.engaged &&""",
 """      if ((m.kind === "surface" || m.kind === "husk") && !m.engaged &&"""),
# 4. tick hunt steps: husk takes its half share by nature
("""        if (snared) steps = snaredSteps(m, steps);
        for (let step = 0; step < steps; step++) this._monsterStep(m, tx, ty);""",
 """        if (m.kind === "husk") steps = huskSteps(m, steps); // Item #6: slow by nature — the step-split discipline as its pace, not a status
        else if (snared) steps = snaredSteps(m, steps);
        for (let step = 0; step < steps; step++) this._monsterStep(m, tx, ty);"""),
# 5. tick drift-home steps: same half pace
("""        const homeSteps = snared ? snaredSteps(m, speed) : speed;""",
 """        const homeSteps = m.kind === "husk" ? huskSteps(m, speed)
          : snared ? snaredSteps(m, speed) : speed;"""),
# 6. rise local count: husks count toward the local hunt bound too
("""          if (!m.alive || m.kind !== "surface" || m.realmId !== player.realmId) continue;""",
 """          if (!m.alive || (m.kind !== "surface" && m.kind !== "husk") || m.realmId !== player.realmId) continue;"""),
# 7. reaper: a resting husk sinks like a surface thing
("""        if (m.kind === "surface") {
          if (m.hx === undefined) { m.hx = m.gx; m.hy = m.gy; }""",
 """        if (m.kind === "surface" || m.kind === "husk") {
          if (m.hx === undefined) { m.hx = m.gx; m.hy = m.gy; }"""),
# 8. realm surface count: husks count toward the cap
("""      if (m.alive && m.kind === "surface" && m.realmId === realmId) n++;""",
 """      if (m.alive && (m.kind === "surface" || m.kind === "husk") && m.realmId === realmId) n++; // Item #6: husks count toward the cap exactly as surface things do"""),
# 9. spawnMonster hp: husk 4
("""      hp: kind === "guardian" ? 6 : kind === "wisp" ? 2 : 2,""",
 """      hp: kind === "guardian" ? 6 : kind === "husk" ? 4 : 2, // Item #6: the husk is hard — four true strikes (the Lance's damage 2 fells it in two)"""),
# 10. spawnMonster role: husk always hunter
("""      role: kind === "surface"
        ? (kernels.hash(`role|${this._monsterSeq}`) % 3 === 0 ? "stalker" : "hunter")
        : kind,""",
 """      role: kind === "surface"
        ? (kernels.hash(`role|${this._monsterSeq}`) % 3 === 0 ? "stalker" : "hunter")
        : kind === "husk" ? "hunter" // Item #6: always a hunter, never a stalker — it comes straight at the fox
        : kind,"""),
# 11. carry comment: husks are carriable like surface things
("""  // does not move: nativeRealmId still names where it rose, and
  // carrying never rewrites it. Only 'surface' monsters are
  // carriable — wisps wait where they were set, and the guardian
  // keeps its hall.""",
 """  // does not move: nativeRealmId still names where it rose, and
  // carrying never rewrites it. 'surface' things and cinder husks
  // (Item #6) are carriable — wisps wait where they were set, and
  // the guardian keeps its hall."""),
# 12. monsterVisible: husk stays shown longer (two phases of three)
("""    if (m.engaged) return true; // EE 995: engaged things do not fade
    return m.phase === 0;""",
 """    if (m.engaged) return true; // EE 995: engaged things do not fade
    // Item #6: the husk does not phase-dance — it stays shown for
    // two phases of three (the Bright Charm's longer glimpse is
    // its natural state, inside this same visibility mechanism).
    if (m.kind === "husk") return m.phase !== 2;
    return m.phase === 0;"""),
# 13. strikeMonster: the pack answers only a surface thing's blow; a husk is solitary
("""        // EE 1034 (item 3): the pack answers a blow. Surface things
        // near a struck thing share its grudge — striking one of a
        // group is striking the group.
        for (const o of this.monsters) {""",
 """        // EE 1034 (item 3): the pack answers a blow. Surface things
        // near a struck thing share its grudge — striking one of a
        // group is striking the group. Item #6: the husk is
        // solitary — its blow calls no pack (and, its kind not
        // being "surface", a pack call never reaches it either).
        if (m.kind === "surface") for (const o of this.monsters) {"""),
# 14. strike log names the husk
("""        `the ${m.kind === "guardian" ? "guardian" : "dark thing"} is struck and holds (${m.hp} left)`);""",
 """        `the ${m.kind === "guardian" ? "guardian" : m.kind === "husk" ? "cinder husk" : "dark thing"} is struck and holds (${m.hp} left)`);"""),
# 15. death scar: a husk fallen abroad names where it rose
("""    this.log("scar", `${realmById(m.realmId).name} ${bx},${bz}`,
      "struck out of the world; the place keeps the scar");""",
 """    this.log("scar", `${realmById(m.realmId).name} ${bx},${bz}`,
      m.kind === "husk" && m.nativeRealmId && m.nativeRealmId !== m.realmId
        ? `struck out of the world; the place keeps the scar — the cinder husk rose in ${realmById(m.nativeRealmId).name}`
        : "struck out of the world; the place keeps the scar");"""),
# 16. husk helpers beside the snare's step-split (its discipline, reused)
("""export function snaredSteps(m, steps) {
  const [whole, acc] = snareStepSplit(m._snareAcc, steps);
  m._snareAcc = acc;
  return whole;
}""",
 """export function snaredSteps(m, steps) {
  const [whole, acc] = snareStepSplit(m._snareAcc, steps);
  m._snareAcc = acc;
  return whole;
}

// Item #6 (THE CINDER HUSK): the husk's own pace. It is slow by
// nature, not by status — the snare's step-split discipline above
// applied through its own accumulator (never the snare's field:
// the husk is deaf, and the two must never share a ledger). Over
// any window it takes exactly half the steps a glimmer takes.
export function huskSteps(m, steps) {
  const [whole, acc] = snareStepSplit(m._huskAcc, steps);
  m._huskAcc = acc;
  return whole;
}

// Item #6: whether an Ashfall scroll rises a husk instead of a
// surface thing — one in four, hashed on the scroll's own identity
// (the realm seed and its coordinates, the phase/role hash idiom),
// so every derivation of the same scroll agrees.
export function huskRises(seed, sx, sy) {
  return kernels.hash(`${seed}|husk|${sx},${sy}`) % 4 === 0;
}"""),
])

edit("game3.js", [
# 1. eyes: banked orange, dimmer than the glimmer's flare
("""  const eyeMat = mat(0x140a00,
    kind === "guardian" ? 0xff9500 : kind === "wisp" ? 0xbfe8ff : 0xff7a00, 2.4);""",
 """  const eyeMat = mat(0x140a00,
    kind === "guardian" ? 0xff9500 : kind === "wisp" ? 0xbfe8ff
      : kind === "husk" ? 0xff5a00 : 0xff7a00,
    kind === "husk" ? 1.2 : 2.4); // Item #6: the husk's eyes are banked — dimmer than the glimmer's flare"""),
# 2. husk mesh variant, after the guardian block (before the base-color capture)
("""  // EE 1023 (item 3): each material's true colors, kept so a struck
  // thing can burn red and then be itself again.""",
 """  if (kind === "husk") {
    // Item #6 (THE CINDER HUSK): a glimmer that burned and did not
    // go out — near-black body, ember-orange studs, emissive crack
    // seams, a low steady light, one step larger than a glimmer.
    g.scale.setScalar(1.3);
    dark.color.set(0x0b0908); dark.emissive.set(0xff4400); dark.emissiveIntensity = 0.35;
    studMat.color.set(0x2a1408); studMat.emissive.set(0xff6a00); studMat.emissiveIntensity = 1.1;
    const seamMat = mat(0x1a0d06, 0xff5500, 1.6);
    for (const [sy2, sz2, len] of [[0.95, 0.12, 0.7], [0.8, -0.26, 0.45], [1.15, -0.05, 0.3]]) {
      const seam = new THREE.Mesh(new THREE.BoxGeometry(0.03, len, 0.07), seamMat);
      seam.position.set(0.54, sy2, sz2);
      g.add(seam);
    }
    const glow = new THREE.PointLight(0xff5a1a, 0.55, 7); // low and steady, never bright
    glow.position.y = 1.0;
    g.add(glow);
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
  // thing can burn red and then be itself again."""),
# 3. intro card under its own name
("""  guardian: { name: "THE KEEPER OF THE DEEP ROOM", epithet: "it has guarded the stone a long time — strike it down" },
};""",
 """  guardian: { name: "THE KEEPER OF THE DEEP ROOM", epithet: "it has guarded the stone a long time — strike it down" },
  husk: { name: "THE CINDER HUSK", epithet: "a glimmer that burned and did not go out — slow, deaf to the flute, and hard to fell" },
};"""),
# 4. introKindKey: husk keeps its own key
("""  return kind === "guardian" || kind === "wisp" ? kind : "surface";""",
 """  return kind === "guardian" || kind === "wisp" || kind === "husk" ? kind : "surface";"""),
# 5. per-frame scale: husk 1.3 (the sync owns the scale, as the guardian's 1.7 shows)
("""      const s = (m.kind === "guardian" ? 1.7 : 1) * (1 + Math.sin(now / 260) * 0.05);""",
 """      const s = (m.kind === "guardian" ? 1.7 : m.kind === "husk" ? 1.3 : 1) * (1 + Math.sin(now / 260) * 0.05);"""),
# 6. the flute never snares the husk
("""    if (m.kind === "guardian" || m.kind === "wisp") continue;""",
 """    if (m.kind === "guardian" || m.kind === "wisp" || m.kind === "husk") continue; // Item #6: the husk is deaf — the snare cannot touch it"""),
# 7. carried company includes husks
("""    if (!m.alive || m.kind !== "surface" || m.realmId !== state.realm) continue;
    const p = monsterWorldPos(m);
    const mdx = p.x - r.x, mdz = p.z - r.z;
    if (mdx * mdx + mdz * mdz <= RIFT_CARRY_RANGE * RIFT_CARRY_RANGE)""",
 """    if (!m.alive || (m.kind !== "surface" && m.kind !== "husk") || m.realmId !== state.realm) continue;
    const p = monsterWorldPos(m);
    const mdx = p.x - r.x, mdz = p.z - r.z;
    if (mdx * mdx + mdz * mdz <= RIFT_CARRY_RANGE * RIFT_CARRY_RANGE)"""),
# 8. a husk blundering into the ring crosses by itself
("""    if (!m.alive || m.kind !== "surface" || m.realmId !== state.realm) continue;
    if (now < (monsterRiftCooldown.get(m.id) || 0)) continue;""",
 """    if (!m.alive || (m.kind !== "surface" && m.kind !== "husk") || m.realmId !== state.realm) continue;
    if (now < (monsterRiftCooldown.get(m.id) || 0)) continue;"""),
])
print("ALL EDITS OK")
