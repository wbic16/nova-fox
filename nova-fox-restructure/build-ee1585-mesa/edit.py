import pathlib, sys
base = pathlib.Path.home() / "nf-repo" / "builds" / "demo116"
def edit(name, pairs):
    p = base / name
    s = p.read_text()
    for old, new, cnt in pairs:
        n = s.count(old)
        assert n == cnt, f"{name}: expected {cnt} of {old[:70]!r}, found {n}"
        s = s.replace(old, new)
    p.write_text(s)
    print(f"{name}: {len(pairs)} edits ok")

edit("world.js", [
  # fight tables
  ('  pillar: [10, 20], // THE PILLAR: Posted at 10, Pillared at 20 — the last unused pair in the grain; a posted thing kindles slowly, like a guard waking in stages\n',
   '  pillar: [10, 20], // THE PILLAR: Posted at 10, Pillared at 20 — the last unused pair in the grain; a posted thing kindles slowly, like a guard waking in stages\n  mesa: [8, 18], // THE MESA: Stepped at 8, Tabled at 18 — no new tick value: the terrace first tick of bracehold/stratum at the withe/pale second deepening; a stepped thing kindles like the terrace it is\n', 1),
  ('  pillar: ["Flagged", "Posted", "Pillared"],\n',
   '  pillar: ["Flagged", "Posted", "Pillared"],\n  mesa: ["Sanded", "Stepped", "Tabled"],\n', 1),
  ('  pillar: ["guard", "lunge", "spit"], // THE PILLAR: guard first, spit last — the stratum\'s cycle reused (the brace-free space is exhausted; reuse is the cast\'s own precedent); its identity is its post and its visibility, not its cycle; all three verbs already exist\n',
   '  pillar: ["guard", "lunge", "spit"], // THE PILLAR: guard first, spit last — the stratum\'s cycle reused (the brace-free space is exhausted; reuse is the cast\'s own precedent); its identity is its post and its visibility, not its cycle; all three verbs already exist\n  mesa: ["guard", "lunge", "spit"], // THE MESA: guard first, spit last — the stratum/pillar cycle reused (the brace-free space is exhausted; reuse is the cast\'s own precedent); its identity is its thinness, its range and its glimpses, not its cycle; all three verbs already exist\n', 1),
  ('reach: 5, pale: 6, pillar: 6 };',
   'reach: 5, pale: 6, pillar: 6, mesa: 6 };', 1),
  # riseKind chain: mesa branch after pillar, before bracehold
  ('            : (realmId === "ni-knight" || realmId === "logos") && braceholdRises(r.seed, sx, sy)',
   '            : realmId === "logos" && mesaRises(r.seed, sx, sy)\n            ? "mesa" // THE MESA: a Logos Prime scroll that would rise a surface thing rises a mesa instead when its hash says so (one in four — see mesaRises); placed BEFORE the bracehold branch, so in Logos the bracehold\'s effective rate is 3/16 while Ni-Knight keeps its pillar-set 3/16 — the two terrace realms end symmetric\n            : (realmId === "ni-knight" || realmId === "logos") && braceholdRises(r.seed, sx, sy)', 1),
  # scar outer list + inner ternary FIRST (its line also matches the generic pattern below)
  ('|| m.kind === "pillar") && m.nativeRealmId', '|| m.kind === "pillar" || m.kind === "mesa") && m.nativeRealmId', 1),
  ('m.kind === "pillar" ? "pillar" : "flicker"', 'm.kind === "pillar" ? "pillar" : m.kind === "mesa" ? "mesa" : "flicker"', 1),
  # shared kind lists (positive)
  ('|| m.kind === "pillar")', '|| m.kind === "pillar" || m.kind === "mesa")', 6),
  # negated kind list L1982
  ('&& m.kind !== "pillar")', '&& m.kind !== "pillar" && m.kind !== "mesa")', 1),
  # hp chain
  ('kind === "reach" ? 3 : kind === "pillar" ? 3 : kind === "pale" ? 2',
   'kind === "reach" ? 3 : kind === "pillar" ? 3 : kind === "mesa" ? 2 : kind === "pale" ? 2', 1),
  # role chain
  ('        : kind === "pillar" ? "stalker" // THE PILLAR: always a stalker, never a hunter — it runs to where the fox is going and posts itself there, in plain view\n',
   '        : kind === "pillar" ? "stalker" // THE PILLAR: always a stalker, never a hunter — it runs to where the fox is going and posts itself there, in plain view\n        : kind === "mesa" ? "hunter" // THE MESA: always a hunter, never a stalker — it comes straight at the fox across the steps, alone on the terraces\n', 1),
  # log-name ternaries (guard / strike / morph)
  ('m.kind === "pillar" ? "pillar" : "dark thing"', 'm.kind === "pillar" ? "pillar" : m.kind === "mesa" ? "mesa" : "dark thing"', 3),
  # spit ternary
  ('(m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;',
   '(m.kind === "husk" || m.kind === "withe" || m.kind === "reach" || m.kind === "mesa") ? 9 : 11;', 1),
  # mesaRises after pillarRises
  ('export function pillarRises(seed, sx, sy) {\n  return kernels.hash(`${seed}|pillar|${sx},${sy}`) % 4 === 0;\n}\n',
   'export function pillarRises(seed, sx, sy) {\n  return kernels.hash(`${seed}|pillar|${sx},${sy}`) % 4 === 0;\n}\n\n// THE MESA: whether a Logos Prime scroll rises a mesa instead\n// of a surface thing — one in four, hashed on the scroll\'s own\n// identity, exactly the huskRises idiom.\nexport function mesaRises(seed, sx, sy) {\n  return kernels.hash(`${seed}|mesa|${sx},${sy}`) % 4 === 0;\n}\n', 1),
])

edit("game3.js", [
  # hurt branch after pillar
  ('    } else if (kind === "pillar") {\n      // THE PILLAR: a stone-flag crack — flag-brick parting as the post breaks.\n      this.tone(158, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -75 });\n      this.noise({ peak: 0.21, decay: 0.2, freq: 860, type: "highpass" });\n',
   '    } else if (kind === "pillar") {\n      // THE PILLAR: a stone-flag crack — flag-brick parting as the post breaks.\n      this.tone(158, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -75 });\n      this.noise({ peak: 0.21, decay: 0.2, freq: 860, type: "highpass" });\n    } else if (kind === "mesa") {\n      // THE MESA: a thin sandstone cap cracking — a table of stone splitting along its step.\n      this.tone(132, { type: "sawtooth", peak: 0.18, decay: 0.2, slide: -48 });\n      this.noise({ peak: 0.22, decay: 0.2, freq: 560, type: "highpass" });\n', 1),
  # morph ternaries
  ('kind === "pillar" ? 118 :', 'kind === "pillar" ? 118 : kind === "mesa" ? 136 :', 1),
  ('kind === "pillar" ? 490 :', 'kind === "pillar" ? 490 : kind === "mesa" ? 550 :', 1),
  # eye ternary
  ('kind === "pillar" ? 0xf0c860 :', 'kind === "pillar" ? 0xf0c860 : kind === "mesa" ? 0xd9a441 :', 1),
  ('kind === "pillar" ? 1.2 :', 'kind === "pillar" ? 1.2 : kind === "mesa" ? 1.4 :', 1),
  # mesh branch after pillar block (anchor: EE 1023 comment following it)
  ('  // EE 1023 (item 3): each material\'s true colors, kept so a struck',
   '''  if (kind === "mesa") {
    // THE MESA: a dark-thing body drawn low, wide and flat-topped
    // like a mesa — a broad sandstone cap slab across the top in
    // gold-sandstone shades so at a distance it reads as one more
    // step of the terrace until it moves; the shared eye pair sits
    // low, under the cap's edge. Wider and flatter than the
    // bracehold: the bracehold plants on a terrace, the mesa is
    // one. NO PointLight of its own — the husk owns the low light.
    dark.color.set(0x120e08);
    body.scale.set(1.5, 0.6, 1.3);
    body.position.y = 0.62;
    const capShades = [0x9a7a44, 0x8a6a38, 0xa8894f, 0x7a5c30];
    capShades.forEach((shade, i) => {
      const slabMat = mat(shade, 0x1a1408, 0.3);
      const slab = new THREE.Mesh(new THREE.BoxGeometry(1.6, 0.16, 1.4), slabMat);
      slab.position.set(0, 0.9 + i * 0.05, 0);
      g.add(slab);
    });
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck''', 1),
  # MONSTER_INTROS after pillar
  ('  pillar: { name: "THE PILLAR", epithet: "a glimmer that learned the ni-knight — it does not chase you, it takes its post on the way you are going and stands in plain view among the pillars; break your line so its post is worthless, and strike on the lunge or the spit, never on its opening guard" },\n',
   '  pillar: { name: "THE PILLAR", epithet: "a glimmer that learned the ni-knight — it does not chase you, it takes its post on the way you are going and stands in plain view among the pillars; break your line so its post is worthless, and strike on the lunge or the spit, never on its opening guard" },\n  mesa: { name: "THE MESA", epithet: "a glimmer that learned the logos — a table of gold sandstone that shows itself one phase in three and is thinner than it looks; hold the ten-pace band where its spit cannot reach, let it close, and finish it in two strikes on its lunge" },\n', 1),
  # introKindKey after pillar
  ('  if (kind === "pillar") return "pillar"; // THE PILLAR: its intro card fires under its own name\n',
   '  if (kind === "pillar") return "pillar"; // THE PILLAR: its intro card fires under its own name\n  if (kind === "mesa") return "mesa"; // THE MESA: its intro card fires under its own name\n', 1),
  # rift-carry view lists x2
  ('&& m.kind !== "pillar")', '&& m.kind !== "pillar" && m.kind !== "mesa")', 2),
])
print("world+game edits complete")
