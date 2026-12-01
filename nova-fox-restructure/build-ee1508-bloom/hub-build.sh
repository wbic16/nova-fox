#!/bin/bash
set +e
cd ~/nf-repo || exit 9
test -d builds/demo97 && { echo "STOP demo97 exists"; exit 8; }
cp -a builds/demo96 builds/demo97 || exit 8
cd builds/demo97 || exit 9
python3 - <<'PY'
import pathlib
def load(n): return pathlib.Path(n).read_text()
def save(n,t): pathlib.Path(n).write_text(t)
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} != {cnt} for: {old[:110]}"
    return t.replace(old,new)
w = load("world.js")
# --- fight tables (NO MONSTER_ACCEL entry for bloom) ---
assert 'bloom' not in w.split('MONSTER_ACCEL')[1].split(';')[0]
w = rep(w, '  withe: [7, 18], // THE WITHE: Loosed at 7, Fallen at 18 — between the thicket\'s kindling and the bracehold\'s slow deepening; its escalation is tempo, not bulk\n',
'  withe: [7, 18], // THE WITHE: Loosed at 7, Fallen at 18 — between the thicket\'s kindling and the bracehold\'s slow deepening; its escalation is tempo, not bulk\n  bloom: [9, 22], // THE BLOOM: Bloomed at 9, Overblown at 22 — between the bracehold\'s deepening and the guardian\'s waking; a lush thing kindles slowly\n')
w = rep(w, '  withe: ["Hung", "Loosed", "Fallen"],\n',
'  withe: ["Hung", "Loosed", "Fallen"],\n  bloom: ["Budded", "Bloomed", "Overblown"],\n')
w = rep(w, '  withe: ["lunge", "guard", "spit"], // THE WITHE: lunge first, guard second — the only unused lunge-led generic sequence; all three verbs already exist\n',
'  withe: ["lunge", "guard", "spit"], // THE WITHE: lunge first, guard second — the only unused lunge-led generic sequence; all three verbs already exist\n  bloom: ["spit", "lunge", "guard"], // THE BLOOM: spit first, guard last — the last unused brace-free generic sequence; it opens at range and closes covered; all three verbs already exist\n')
w = rep(w, 'thicket: 5, withe: 6 };', 'thicket: 5, withe: 6, bloom: 6 };')
# --- riseKind chain: Orchid Flow branch after the withe branch ---
w = rep(w, '''            : realmId === "willow" && witheRises(r.seed, sx, sy)
            ? "withe" // THE WITHE: a Best Willow scroll that would rise a surface thing rises a withe instead when its hash says so (one in four — see witheRises)
''',
'''            : realmId === "willow" && witheRises(r.seed, sx, sy)
            ? "withe" // THE WITHE: a Best Willow scroll that would rise a surface thing rises a withe instead when its hash says so (one in four — see witheRises)
            : realmId === "orchid" && bloomRises(r.seed, sx, sy)
            ? "bloom" // THE BLOOM: an Orchid Flow scroll that would rise a surface thing rises a bloom instead when its hash says so (one in four — see bloomRises)
''')
# --- generic hunt lists (withe precedent: bloom joins every generic list) ---
G = 'm.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe"'
GT = G + ' || m.kind === "bloom"'
w = rep(w, f'if ({G}) {{\n        if ((m.reengageTicks || 0) > 0) {{', f'if ({GT}) {{\n        if ((m.reengageTicks || 0) > 0) {{')
w = rep(w, f'if (({G}) && !m.engaged && !heldOff && !guardOn &&', f'if (({GT}) && !m.engaged && !heldOff && !guardOn &&')
w = rep(w, f'if (({G}) && (m.engaged || m.aggro)) {{', f'if (({GT}) && (m.engaged || m.aggro)) {{')
w = rep(w, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe") || m.realmId !== player.realmId) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom") || m.realmId !== player.realmId) continue;')
w = rep(w, f'if ({G}) {{\n          if (m.hx === undefined)', f'if ({GT}) {{\n          if (m.hx === undefined)')
w = rep(w, f'if (m.alive && ({G}) && m.realmId === realmId) n++;', f'if (m.alive && ({GT}) && m.realmId === realmId) n++;')
w = rep(w, f'if (({G}) && m.engaged) this._disengage(m);', f'if (({GT}) && m.engaged) this._disengage(m);')
# --- SOLITARY assertions: bloom in NO pack list, NO _noteSeen either way ---
assert 'm.kind === "bloom") this._noteSeen' not in w and '"bloom") this._noteSeen' not in w
assert w.count('o.kind !== "thicket")') == 2, "pack recipient lists must stay untouched (2)"
# pack strike-share lists must NOT name bloom (they name surface/flicker/undercut/thicket only)
assert 'm.kind === "bloom") for (const o' not in w
# --- spawn hp + role ---
w = rep(w, 'kind === "withe" ? 3 : kind === "surface" ? 3', 'kind === "withe" ? 3 : kind === "bloom" ? 3 : kind === "surface" ? 3')
w = rep(w, '''        : kind === "withe" ? "hunter" // THE WITHE: always a hunter, never a stalker — it comes straight at the fox, alone in the strands
''',
'''        : kind === "withe" ? "hunter" // THE WITHE: always a hunter, never a stalker — it comes straight at the fox, alone in the strands
        : kind === "bloom" ? "hunter" // THE BLOOM: always a hunter, never a stalker — it comes straight at the fox, alone in the lush
''')
# --- visibility: phase !== 2, one branch on the husk/bracehold pattern ---
w = rep(w, '    if (m.kind === "bracehold") return m.phase !== 2; // THE BRACEHOLD: a planted thing does not phase-dance either — shown two phases of three, like the husk\n',
'    if (m.kind === "bracehold") return m.phase !== 2; // THE BRACEHOLD: a planted thing does not phase-dance either — shown two phases of three, like the husk\n    if (m.kind === "bloom") return m.phase !== 2; // THE BLOOM: the lush holds it in the light — it does not phase-dance either; shown two phases of three, like the husk, at normal pace\n')
# --- naming ternaries (braces / struck / morph): 3 dark-thing chains ---
n_dt = w.count(': m.kind === "withe" ? "withe" : "dark thing"}')
assert n_dt == 3, f"dark-thing ternary count {n_dt}"
w = w.replace(': m.kind === "withe" ? "withe" : "dark thing"}', ': m.kind === "withe" ? "withe" : m.kind === "bloom" ? "bloom" : "dark thing"}')
# --- scar list + inner ternary ---
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom") && m.nativeRealmId')
w = rep(w, ': m.kind === "withe" ? "withe" : "flicker"} rose in', ': m.kind === "withe" ? "withe" : m.kind === "bloom" ? "bloom" : "flicker"} rose in')
# --- spit range: ternary must NOT be extended (range 9 stays husk+withe) ---
assert 'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe") ? 9 : 11;' in w
# --- bloomRises beside witheRises ---
w = rep(w, '''export function witheRises(seed, sx, sy) {
  return kernels.hash(`${seed}|withe|${sx},${sy}`) % 4 === 0;
}
''',
'''export function witheRises(seed, sx, sy) {
  return kernels.hash(`${seed}|withe|${sx},${sy}`) % 4 === 0;
}

// THE BLOOM: whether an Orchid Flow scroll rises a bloom instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function bloomRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bloom|${sx},${sy}`) % 4 === 0;
}
''')
save("world.js", w); print("world.js ok, bloom mentions:", w.count("bloom"))
g = load("game3.js")
# monsterHurt bloom branch (before undercut)
g = rep(g, '''    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''',
'''    } else if (kind === "bloom") {
      // THE BLOOM: a soft petal tear and a sigh of scent — a bloom opening further as it breaks.
      this.tone(185, { type: "sawtooth", peak: 0.15, decay: 0.2, slide: -65 });
      this.noise({ peak: 0.2, decay: 0.22, freq: 1100, type: "highpass" });
    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''')
# monsterMorph kind values (bloom takes 144 / 580)
g = rep(g, 'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "stratum" ? 104 : kind === "thicket" ? 112 : kind === "withe" ? 128 : kind === "flicker" ? 330 : 220',
'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "stratum" ? 104 : kind === "thicket" ? 112 : kind === "withe" ? 128 : kind === "bloom" ? 144 : kind === "flicker" ? 330 : 220')
g = rep(g, 'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "stratum" ? 380 : kind === "thicket" ? 460 : kind === "withe" ? 520 : kind === "flicker" ? 1400 : 900',
'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "stratum" ? 380 : kind === "thicket" ? 460 : kind === "withe" ? 520 : kind === "bloom" ? 580 : kind === "flicker" ? 1400 : 900')
# shared eye pair: bloom colour / flare (eyes at the throat of the bloom)
g = rep(g, ': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "stratum" ? 0xc8d4e0 : kind === "thicket" ? 0xa8c686 : kind === "withe" ? 0xb8c8a0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,',
': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "stratum" ? 0xc8d4e0 : kind === "thicket" ? 0xa8c686 : kind === "withe" ? 0xb8c8a0 : kind === "bloom" ? 0xf0b8d8 : kind === "flicker" ? 0xe8ffff : 0xff7a00,')
g = rep(g, 'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "stratum" ? 1.4 : kind === "thicket" ? 1.5 : kind === "withe" ? 1.3 : kind === "flicker" ? 3.2 : 2.4);',
'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "stratum" ? 1.4 : kind === "thicket" ? 1.5 : kind === "withe" ? 1.3 : kind === "bloom" ? 1.45 : kind === "flicker" ? 3.2 : 2.4);')
# buildMonsterMesh bloom branch, after the withe branch
anchor = '''  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
'''
g = rep(g, anchor, '''  }
  if (kind === "bloom") {
    // THE BLOOM: a dark-thing body opened into broad petal planes
    // like an orchid bloom — it reads as one more flower-head in
    // the lush until it moves; the shared eye pair sits at the
    // throat of the bloom. NO PointLight of its own — the husk
    // owns the low light; this thing owns the opening.
    dark.color.set(0x140a16);
    body.scale.set(1.05, 0.75, 1.05);
    body.position.y = 0.82;
    const petalShades = [0x2a1430, 0x351a3a, 0x241026, 0x3d2044, 0x2e1834, 0x1e0e24];
    petalShades.forEach((shade, i) => {
      const petalMat = mat(shade, 0x2a0a30, 0.35);
      const petal = new THREE.Mesh(new THREE.BoxGeometry(0.62, 0.08, 0.34), petalMat);
      const ang = (i / petalShades.length) * Math.PI * 2;
      petal.position.set(Math.cos(ang) * 0.42, 1.18 + (i % 2) * 0.1, Math.sin(ang) * 0.42);
      petal.rotation.y = -ang;
      petal.rotation.z = 0.35;
      g.add(petal);
    });
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
''')
# MONSTER_INTROS + introKindKey
g = rep(g, '  withe: { name: "THE WITHE", epithet: "a glimmer that learned the willow — it hangs in the long strands and comes down them fast; its spit falls short, so stand off at ten paces and strike on the spit beat, never the guard" },\n',
'  withe: { name: "THE WITHE", epithet: "a glimmer that learned the willow — it hangs in the long strands and comes down them fast; its spit falls short, so stand off at ten paces and strike on the spit beat, never the guard" },\n  bloom: { name: "THE BLOOM", epithet: "a glimmer that learned the orchid — it blooms in view in the lushest ground and does not hide; its spit comes first at full range, so close on the lunge and strike early, never on its closing guard" },\n')
g = rep(g, '  if (kind === "withe") return "withe"; // THE WITHE: its intro card fires under its own name\n',
'  if (kind === "withe") return "withe"; // THE WITHE: its intro card fires under its own name\n  if (kind === "bloom") return "bloom"; // THE BLOOM: its intro card fires under its own name\n')
# rift-carry view lists x2 (carriable)
g = rep(g, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe") || m.realmId !== state.realm) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom") || m.realmId !== state.realm) continue;', cnt=2)
save("game3.js", g); print("game3.js ok, bloom mentions:", g.count("bloom"))
t = load("test3.mjs")
t = rep(t, 'undercutRises, stratumRises, thicketRises, witheRises,', 'undercutRises, stratumRises, thicketRises, witheRises, bloomRises,')
save("test3.mjs", t); print("test3.mjs import ok")
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
