#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "HEAD=$(git rev-parse HEAD)"
test -d builds/demo100 && { echo "STOP demo100 exists"; exit 8; }
cp -a builds/demo99 builds/demo100 || exit 8
cd builds/demo100 || exit 9
python3 - <<'PY'
import pathlib
def load(n): return pathlib.Path(n).read_text()
def save(n,t): pathlib.Path(n).write_text(t)
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} != {cnt} for: {old[:110]}"
    return t.replace(old,new)
w = load("world.js")
assert 'pillar' not in w.split('MONSTER_ACCEL')[1].split(';')[0], "pillar must not be in MONSTER_ACCEL"
w = rep(w, '''  pale: [6, 18], // THE PALE: Shaled at 6, Bared at 18 — the thicket's first tick at a slower second deepening; a dusting kindles as the light works on it
''','''  pale: [6, 18], // THE PALE: Shaled at 6, Bared at 18 — the thicket's first tick at a slower second deepening; a dusting kindles as the light works on it
  pillar: [10, 20], // THE PILLAR: Posted at 10, Pillared at 20 — the last unused pair in the grain; a posted thing kindles slowly, like a guard waking in stages
''')
w = rep(w, '''  pale: ["Dusted", "Shaled", "Bared"],
''','''  pale: ["Dusted", "Shaled", "Bared"],
  pillar: ["Flagged", "Posted", "Pillared"],
''')
w = rep(w, '''  pale: ["spit", "lunge", "guard"], // THE PALE: spit first, guard last — the bloom's cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its light and its thinness, not its cycle; all three verbs already exist
''','''  pale: ["spit", "lunge", "guard"], // THE PALE: spit first, guard last — the bloom's cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its light and its thinness, not its cycle; all three verbs already exist
  pillar: ["guard", "lunge", "spit"], // THE PILLAR: guard first, spit last — the stratum's cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its post and its visibility, not its cycle; all three verbs already exist
''')
w = rep(w, 'thicket: 5, withe: 6, bloom: 6, reach: 5, pale: 6 };', 'thicket: 5, withe: 6, bloom: 6, reach: 5, pale: 6, pillar: 6 };')
# riseKind: pillar branch BEFORE bracehold branch
w = rep(w, '''            : realmId === "halycon" && paleRises(r.seed, sx, sy)
            ? "pale" // THE PALE: a Halycon Vector scroll that would rise a surface thing rises a pale instead when its hash says so (one in four — see paleRises)
            : (realmId === "ni-knight" || realmId === "logos") && braceholdRises(r.seed, sx, sy)
''','''            : realmId === "halycon" && paleRises(r.seed, sx, sy)
            ? "pale" // THE PALE: a Halycon Vector scroll that would rise a surface thing rises a pale instead when its hash says so (one in four — see paleRises)
            : realmId === "ni-knight" && pillarRises(r.seed, sx, sy)
            ? "pillar" // THE PILLAR: a Ni-Knight scroll that would rise a surface thing rises a pillar instead when its hash says so (one in four — see pillarRises); placed BEFORE the bracehold branch, so in Ni-Knight the bracehold's effective rate is 3/16 while Logos keeps 1/4
            : (realmId === "ni-knight" || realmId === "logos") && braceholdRises(r.seed, sx, sy)
''')
G = 'm.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale"'
GT = G + ' || m.kind === "pillar"'
w = rep(w, f'if ({G}) {{\n        if ((m.reengageTicks || 0) > 0) {{', f'if ({GT}) {{\n        if ((m.reengageTicks || 0) > 0) {{')
w = rep(w, f'if (({G}) && !m.engaged && !heldOff && !guardOn &&', f'if (({GT}) && !m.engaged && !heldOff && !guardOn &&')
w = rep(w, f'if (({G}) && (m.engaged || m.aggro)) {{', f'if (({GT}) && (m.engaged || m.aggro)) {{')
w = rep(w, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach" && m.kind !== "pale") || m.realmId !== player.realmId) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach" && m.kind !== "pale" && m.kind !== "pillar") || m.realmId !== player.realmId) continue;')
w = rep(w, f'if ({G}) {{\n          if (m.hx === undefined)', f'if ({GT}) {{\n          if (m.hx === undefined)')
w = rep(w, f'if (m.alive && ({G}) && m.realmId === realmId) n++;', f'if (m.alive && ({GT}) && m.realmId === realmId) n++;')
w = rep(w, f'if (({G}) && m.engaged) this._disengage(m);', f'if (({GT}) && m.engaged) this._disengage(m);')
assert 'm.kind === "pillar") this._noteSeen' not in w and '"pillar") this._noteSeen' not in w
assert w.count('o.kind !== "thicket")') == 2, "pack recipient lists must stay untouched (2)"
w = rep(w, 'kind === "reach" ? 3 : kind === "pale" ? 2 : kind === "surface" ? 3', 'kind === "reach" ? 3 : kind === "pillar" ? 3 : kind === "pale" ? 2 : kind === "surface" ? 3')
w = rep(w, '''        : kind === "pale" ? "hunter" // THE PALE: always a hunter, never a stalker — it comes straight at the fox across the bare flats, alone in the light
''','''        : kind === "pale" ? "hunter" // THE PALE: always a hunter, never a stalker — it comes straight at the fox across the bare flats, alone in the light
        : kind === "pillar" ? "stalker" // THE PILLAR: always a stalker, never a hunter — it runs to where the fox is going and posts itself there, in plain view
''')
w = rep(w, '    if (m.kind === "pale") return m.phase !== 2; // THE PALE: the brightest light in the world holds it in view — it does not phase-dance either; shown two phases of three, like the husk, at normal pace\n',
'    if (m.kind === "pale") return m.phase !== 2; // THE PALE: the brightest light in the world holds it in view — it does not phase-dance either; shown two phases of three, like the husk, at normal pace\n    if (m.kind === "pillar") return m.phase !== 2; // THE PILLAR: on treeless flagged stone the realm holds it in view — it does not phase-dance either; shown two phases of three, like the husk, at normal pace\n')
n_dt = w.count(': m.kind === "pale" ? "pale" : "dark thing"}')
assert n_dt == 3, f"dark-thing ternary count {n_dt}"
w = w.replace(': m.kind === "pale" ? "pale" : "dark thing"}', ': m.kind === "pale" ? "pale" : m.kind === "pillar" ? "pillar" : "dark thing"}')
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach" || m.kind === "pale" || m.kind === "pillar") && m.nativeRealmId')
w = rep(w, ': m.kind === "pale" ? "pale" : "flicker"} rose in', ': m.kind === "pale" ? "pale" : m.kind === "pillar" ? "pillar" : "flicker"} rose in')
assert 'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;' in w
assert 'm.kind === "pillar") ? 9' not in w
w = rep(w, '''export function paleRises(seed, sx, sy) {
  return kernels.hash(`${seed}|pale|${sx},${sy}`) % 4 === 0;
}
''','''export function paleRises(seed, sx, sy) {
  return kernels.hash(`${seed}|pale|${sx},${sy}`) % 4 === 0;
}

// THE PILLAR: whether a Ni-Knight scroll rises a pillar instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function pillarRises(seed, sx, sy) {
  return kernels.hash(`${seed}|pillar|${sx},${sy}`) % 4 === 0;
}
''')
save("world.js", w); print("world.js ok, pillar mentions:", w.count("pillar"))
g = load("game3.js")
g = rep(g, '''    } else if (kind === "pale") {
      // THE PALE: a dry dust tear — grit and shale parting as the dusting breaks.
      this.tone(175, { type: "sawtooth", peak: 0.16, decay: 0.2, slide: -70 });
      this.noise({ peak: 0.2, decay: 0.2, freq: 950, type: "highpass" });
    } else if (kind === "undercut") {
''','''    } else if (kind === "pale") {
      // THE PALE: a dry dust tear — grit and shale parting as the dusting breaks.
      this.tone(175, { type: "sawtooth", peak: 0.16, decay: 0.2, slide: -70 });
      this.noise({ peak: 0.2, decay: 0.2, freq: 950, type: "highpass" });
    } else if (kind === "pillar") {
      // THE PILLAR: a stone-flag crack — flag-brick parting as the post breaks.
      this.tone(158, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -75 });
      this.noise({ peak: 0.21, decay: 0.2, freq: 860, type: "highpass" });
    } else if (kind === "undercut") {
''')
g = rep(g, 'kind === "thicket" ? 112 : kind === "withe" ? 128 : kind === "bloom" ? 144 : kind === "pale" ? 148',
'kind === "thicket" ? 112 : kind === "pillar" ? 118 : kind === "withe" ? 128 : kind === "bloom" ? 144 : kind === "pale" ? 148')
g = rep(g, 'kind === "thicket" ? 460 : kind === "withe" ? 520 : kind === "bloom" ? 580 : kind === "pale" ? 610',
'kind === "thicket" ? 460 : kind === "pillar" ? 490 : kind === "withe" ? 520 : kind === "bloom" ? 580 : kind === "pale" ? 610')
g = rep(g, ': kind === "bloom" ? 0xf0b8d8 : kind === "pale" ? 0xd8d8c8 : kind === "reach" ? 0xe0d0a0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,',
': kind === "bloom" ? 0xf0b8d8 : kind === "pale" ? 0xd8d8c8 : kind === "pillar" ? 0xf0c860 : kind === "reach" ? 0xe0d0a0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,')
g = rep(g, 'kind === "bloom" ? 1.45 : kind === "pale" ? 1.5 : kind === "reach" ? 1.35 : kind === "flicker" ? 3.2 : 2.4);',
'kind === "bloom" ? 1.45 : kind === "pale" ? 1.5 : kind === "pillar" ? 1.2 : kind === "reach" ? 1.35 : kind === "flicker" ? 3.2 : 2.4);')
anchor = '''  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
'''
g = rep(g, anchor, '''  }
  if (kind === "pillar") {
    // THE PILLAR: a dark-thing body drawn tall and narrow like a
    // standing pillar — columnar, capital-crowned; a flat capital
    // slab across the top in flag-brick shades so at a distance it
    // reads as one more pillar of the realm until it steps off its
    // post; the shared eye pair sits high, just under the capital.
    // A low plinth, deliberately smaller than the bracehold's
    // terrace plinth: the bracehold plants, the pillar stands.
    // NO PointLight of its own — the husk owns the low light.
    dark.color.set(0x0e1016);
    body.scale.set(0.8, 1.45, 0.8);
    body.position.y = 1.05;
    const capitalMat = mat(0x2f2a20, 0x1a1408, 0.3);
    const capital = new THREE.Mesh(new THREE.BoxGeometry(1.0, 0.18, 1.0), capitalMat);
    capital.position.y = 1.82;
    g.add(capital);
    const capShades = [0x383126, 0x272219, 0x40382a];
    capShades.forEach((shade, i) => {
      const slabMat = mat(shade, 0x1a1408, 0.3);
      const slab = new THREE.Mesh(new THREE.BoxGeometry(0.3, 0.1, 0.3), slabMat);
      slab.position.set(-0.3 + i * 0.3, 1.68, (i % 2 === 0 ? 0.3 : -0.3));
      g.add(slab);
    });
    const plinth = new THREE.Mesh(new THREE.BoxGeometry(1.1, 0.16, 1.1), legMat);
    plinth.position.y = 0.08;
    g.add(plinth);
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
''')
g = rep(g, '''  pale: { name: "THE PALE", epithet: "a glimmer that learned the halycon — the brightest light in the world could not burn it off; it stays in view and comes straight across the bare flats, so close and finish it in two strikes, never trade shots at range" },
''','''  pale: { name: "THE PALE", epithet: "a glimmer that learned the halycon — the brightest light in the world could not burn it off; it stays in view and comes straight across the bare flats, so close and finish it in two strikes, never trade shots at range" },
  pillar: { name: "THE PILLAR", epithet: "a glimmer that learned the ni-knight — it does not chase you, it takes its post on the way you are going and stands in plain view among the pillars; break your line so its post is worthless, and strike on the lunge or the spit, never on its opening guard" },
''')
g = rep(g, '''  if (kind === "pale") return "pale"; // THE PALE: its intro card fires under its own name
''','''  if (kind === "pale") return "pale"; // THE PALE: its intro card fires under its own name
  if (kind === "pillar") return "pillar"; // THE PILLAR: its intro card fires under its own name
''')
g = rep(g, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach" && m.kind !== "pale") || m.realmId !== state.realm) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach" && m.kind !== "pale" && m.kind !== "pillar") || m.realmId !== state.realm) continue;', cnt=2)
save("game3.js", g); print("game3.js ok, pillar mentions:", g.count("pillar"))
t = load("test3.mjs")
t = rep(t, 'witheRises, bloomRises, reachRises, paleRises,', 'witheRises, bloomRises, reachRises, paleRises, pillarRises,')
save("test3.mjs", t); print("test3.mjs import ok")
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
wc -l world.js game3.js test3.mjs
sha256sum ../demo99/build3.py build3.py; diff -q ../demo99/build3.py build3.py && echo "build3.py identical"
