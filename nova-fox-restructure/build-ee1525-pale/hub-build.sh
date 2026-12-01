#!/bin/bash
set +e
cd ~/nf-repo || exit 9
test -d builds/demo99 && { echo "STOP demo99 exists"; exit 8; }
cp -a builds/demo98 builds/demo99 || exit 8
cd builds/demo99 || exit 9
python3 - <<'PY'
import pathlib
def load(n): return pathlib.Path(n).read_text()
def save(n,t): pathlib.Path(n).write_text(t)
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} != {cnt} for: {old[:110]}"
    return t.replace(old,new)
w = load("world.js")
# --- fight tables (NO MONSTER_ACCEL entry for pale) ---
assert 'pale' not in w.split('MONSTER_ACCEL')[1].split(';')[0], "pale must not be in MONSTER_ACCEL"
w = rep(w, '''  reach: [7, 17], // THE REACH: Level at 7, Crossed at 17 — between the thicket's kindling and the withe's falling; a level thing kindles at a measured pace
''',
'''  reach: [7, 17], // THE REACH: Level at 7, Crossed at 17 — between the thicket's kindling and the withe's falling; a level thing kindles at a measured pace
  pale: [6, 18], // THE PALE: Shaled at 6, Bared at 18 — the thicket's first tick at a slower second deepening; a dusting kindles as the light works on it
''')
w = rep(w, '''  reach: ["Flat", "Level", "Crossed"],
''',
'''  reach: ["Flat", "Level", "Crossed"],
  pale: ["Dusted", "Shaled", "Bared"],
''')
w = rep(w, '''  reach: ["lunge", "spit", "guard"], // THE REACH: lunge first, spit second — the surface/flicker cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its role and its range, not its cycle; all three verbs already exist
''',
'''  reach: ["lunge", "spit", "guard"], // THE REACH: lunge first, spit second — the surface/flicker cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its role and its range, not its cycle; all three verbs already exist
  pale: ["spit", "lunge", "guard"], // THE PALE: spit first, guard last — the bloom's cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its light and its thinness, not its cycle; all three verbs already exist
''')
w = rep(w, 'thicket: 5, withe: 6, bloom: 6, reach: 5 };', 'thicket: 5, withe: 6, bloom: 6, reach: 5, pale: 6 };')
# --- riseKind chain: Halycon Vector branch after the reach branch ---
w = rep(w, '''            : realmId === "plain" && reachRises(r.seed, sx, sy)
            ? "reach" // THE REACH: a Plain View scroll that would rise a surface thing rises a reach instead when its hash says so (one in four — see reachRises)
''',
'''            : realmId === "plain" && reachRises(r.seed, sx, sy)
            ? "reach" // THE REACH: a Plain View scroll that would rise a surface thing rises a reach instead when its hash says so (one in four — see reachRises)
            : realmId === "halycon" && paleRises(r.seed, sx, sy)
            ? "pale" // THE PALE: a Halycon Vector scroll that would rise a surface thing rises a pale instead when its hash says so (one in four — see paleRises)
''')
# --- generic hunt lists (reach precedent: pale joins every generic list) ---
G = 'm.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach"'
GT = G + ' || m.kind === "pale"'
w = rep(w, f'if ({G}) {{\n        if ((m.reengageTicks || 0) > 0) {{', f'if ({GT}) {{\n        if ((m.reengageTicks || 0) > 0) {{')
w = rep(w, f'if (({G}) && !m.engaged && !heldOff && !guardOn &&', f'if (({GT}) && !m.engaged && !heldOff && !guardOn &&')
w = rep(w, f'if (({G}) && (m.engaged || m.aggro)) {{', f'if (({GT}) && (m.engaged || m.aggro)) {{')
w = rep(w, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach") || m.realmId !== player.realmId) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach" && m.kind !== "pale") || m.realmId !== player.realmId) continue;')
w = rep(w, f'if ({G}) {{\n          if (m.hx === undefined)', f'if ({GT}) {{\n          if (m.hx === undefined)')
w = rep(w, f'if (m.alive && ({G}) && m.realmId === realmId) n++;', f'if (m.alive && ({GT}) && m.realmId === realmId) n++;')
w = rep(w, f'if (({G}) && m.engaged) this._disengage(m);', f'if (({GT}) && m.engaged) this._disengage(m);')
# --- SOLITARY assertions: pale in NO pack list, NO _noteSeen either way ---
assert 'm.kind === "pale") this._noteSeen' not in w and '"pale") this._noteSeen' not in w
assert w.count('o.kind !== "thicket")') == 2, "pack recipient lists must stay untouched (2)"
assert 'm.kind === "pale") for (const o' not in w
# --- spawn hp (2) + role (hunter only, beside the reach entry) ---
w = rep(w, 'kind === "reach" ? 3 : kind === "surface" ? 3', 'kind === "reach" ? 3 : kind === "pale" ? 2 : kind === "surface" ? 3')
w = rep(w, '''        : kind === "reach" ? "stalker" // THE REACH: always a stalker, never a hunter — it runs to cut the fox off, across the flat
''',
'''        : kind === "reach" ? "stalker" // THE REACH: always a stalker, never a hunter — it runs to cut the fox off, across the flat
        : kind === "pale" ? "hunter" // THE PALE: always a hunter, never a stalker — it comes straight at the fox across the bare flats, alone in the light
''')
# --- visibility: phase !== 2, one added branch beside the bloom branch ---
w = rep(w, '    if (m.kind === "bloom") return m.phase !== 2; // THE BLOOM: the lush holds it in the light — it does not phase-dance either; shown two phases of three, like the husk, at normal pace\n',
'    if (m.kind === "bloom") return m.phase !== 2; // THE BLOOM: the lush holds it in the light — it does not phase-dance either; shown two phases of three, like the husk, at normal pace\n    if (m.kind === "pale") return m.phase !== 2; // THE PALE: the brightest light in the world holds it in view — it does not phase-dance either; shown two phases of three, like the husk, at normal pace\n')
# --- naming ternaries (braces / struck / morph): 3 dark-thing chains ---
n_dt = w.count(': m.kind === "reach" ? "reach" : "dark thing"}')
assert n_dt == 3, f"dark-thing ternary count {n_dt}"
w = w.replace(': m.kind === "reach" ? "reach" : "dark thing"}', ': m.kind === "reach" ? "reach" : m.kind === "pale" ? "pale" : "dark thing"}')
# --- scar list + inner ternary (carried scar names Halycon Vector) ---
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale") && m.nativeRealmId')
w = rep(w, ': m.kind === "reach" ? "reach" : "flicker"} rose in', ': m.kind === "reach" ? "reach" : m.kind === "pale" ? "pale" : "flicker"} rose in')
# --- spit range: ternary must NOT be extended (range 11 standard for pale) ---
assert 'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;' in w
assert 'm.kind === "pale") ? 9' not in w
# --- paleRises after reachRises ---
w = rep(w, '''export function reachRises(seed, sx, sy) {
  return kernels.hash(`${seed}|reach|${sx},${sy}`) % 4 === 0;
}
''',
'''export function reachRises(seed, sx, sy) {
  return kernels.hash(`${seed}|reach|${sx},${sy}`) % 4 === 0;
}

// THE PALE: whether a Halycon Vector scroll rises a pale instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function paleRises(seed, sx, sy) {
  return kernels.hash(`${seed}|pale|${sx},${sy}`) % 4 === 0;
}
''')
save("world.js", w); print("world.js ok, pale mentions:", w.count("pale"))
g = load("game3.js")
# monsterHurt pale branch (after reach, before undercut) — design values
g = rep(g, '''    } else if (kind === "reach") {
      // THE REACH: a long low tearing rush — wind across dry grass, cut short as the crossing breaks.
      this.tone(160, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -80 });
      this.noise({ peak: 0.22, decay: 0.2, freq: 800, type: "highpass" });
    } else if (kind === "undercut") {
''',
'''    } else if (kind === "reach") {
      // THE REACH: a long low tearing rush — wind across dry grass, cut short as the crossing breaks.
      this.tone(160, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -80 });
      this.noise({ peak: 0.22, decay: 0.2, freq: 800, type: "highpass" });
    } else if (kind === "pale") {
      // THE PALE: a dry dust tear — grit and shale parting as the dusting breaks.
      this.tone(175, { type: "sawtooth", peak: 0.16, decay: 0.2, slide: -70 });
      this.noise({ peak: 0.2, decay: 0.2, freq: 950, type: "highpass" });
    } else if (kind === "undercut") {
''')
# monsterMorph kind values (pale takes 148 / 610, between bloom and reach)
g = rep(g, 'kind === "bloom" ? 144 : kind === "reach" ? 152 : kind === "flicker" ? 330 : 220',
'kind === "bloom" ? 144 : kind === "pale" ? 148 : kind === "reach" ? 152 : kind === "flicker" ? 330 : 220')
g = rep(g, 'kind === "bloom" ? 580 : kind === "reach" ? 640 : kind === "flicker" ? 1400 : 900',
'kind === "bloom" ? 580 : kind === "pale" ? 610 : kind === "reach" ? 640 : kind === "flicker" ? 1400 : 900')
# shared eye pair: pale colour 0xd8d8c8 / flare 1.5 (eyes low at the front)
g = rep(g, ': kind === "bloom" ? 0xf0b8d8 : kind === "reach" ? 0xe0d0a0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,',
': kind === "bloom" ? 0xf0b8d8 : kind === "pale" ? 0xd8d8c8 : kind === "reach" ? 0xe0d0a0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,')
g = rep(g, 'kind === "bloom" ? 1.45 : kind === "reach" ? 1.35 : kind === "flicker" ? 3.2 : 2.4);',
'kind === "bloom" ? 1.45 : kind === "pale" ? 1.5 : kind === "reach" ? 1.35 : kind === "flicker" ? 3.2 : 2.4);')
# buildMonsterMesh pale branch, after the reach branch
anchor = '''  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
'''
g = rep(g, anchor, '''  }
  if (kind === "pale") {
    // THE PALE: a dark-thing body flattened and spread thin like
    // a dusting that never settled — low, wide, pale-rimmed; flat
    // dust planes across its back in the surface's own two
    // substances (sandstone pale, shale grey) so at rest it reads
    // as one more dusted patch of the flats; the shared eye pair
    // sits low at the front. NO PointLight of its own — the husk
    // owns the low light; this thing owns the exposure.
    dark.color.set(0x12100c);
    body.scale.set(1.35, 0.55, 1.1);
    body.position.y = 0.55;
    const dustShades = [0x2a2418, 0x33291a, 0x23231f, 0x3a2f1e];
    dustShades.forEach((shade, i) => {
      const slabMat = mat(shade, 0x1a1408, 0.3);
      const slab = new THREE.Mesh(new THREE.BoxGeometry(0.55, 0.08, 0.5), slabMat);
      slab.position.set(-0.5 + i * 0.33, 0.72, (i % 2 === 0 ? 0.18 : -0.18));
      g.add(slab);
    });
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
''')
# MONSTER_INTROS + introKindKey
g = rep(g, '''  reach: { name: "THE REACH", epithet: "a glimmer that learned the plain — it does not chase you, it crosses to where you are going; its spit reaches only nine, so the ten-pace band is safe footing, but never run a straight line on the flat" },
''',
'''  reach: { name: "THE REACH", epithet: "a glimmer that learned the plain — it does not chase you, it crosses to where you are going; its spit reaches only nine, so the ten-pace band is safe footing, but never run a straight line on the flat" },
  pale: { name: "THE PALE", epithet: "a glimmer that learned the halycon — the brightest light in the world could not burn it off; it stays in view and comes straight across the bare flats, so close and finish it in two strikes, never trade shots at range" },
''')
g = rep(g, '''  if (kind === "reach") return "reach"; // THE REACH: its intro card fires under its own name
''',
'''  if (kind === "reach") return "reach"; // THE REACH: its intro card fires under its own name
  if (kind === "pale") return "pale"; // THE PALE: its intro card fires under its own name
''')
# rift-carry view lists x2 (carriable)
g = rep(g, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach") || m.realmId !== state.realm) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach" && m.kind !== "pale") || m.realmId !== state.realm) continue;', cnt=2)
save("game3.js", g); print("game3.js ok, pale mentions:", g.count("pale"))
t = load("test3.mjs")
t = rep(t, 'witheRises, bloomRises, reachRises,', 'witheRises, bloomRises, reachRises, paleRises,')
save("test3.mjs", t); print("test3.mjs import ok")
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
