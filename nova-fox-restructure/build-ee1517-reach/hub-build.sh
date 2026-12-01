#!/bin/bash
set +e
cd ~/nf-repo || exit 9
test -d builds/demo98 && { echo "STOP demo98 exists"; exit 8; }
cp -a builds/demo97 builds/demo98 || exit 8
cd builds/demo98 || exit 9
python3 - <<'PY'
import pathlib
def load(n): return pathlib.Path(n).read_text()
def save(n,t): pathlib.Path(n).write_text(t)
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} != {cnt} for: {old[:110]}"
    return t.replace(old,new)
w = load("world.js")
# --- fight tables (NO MONSTER_ACCEL entry for reach) ---
assert 'reach' not in w.split('MONSTER_ACCEL')[1].split(';')[0]
w = rep(w, '''  bloom: [9, 22], // THE BLOOM: Bloomed at 9, Overblown at 22 — between the bracehold's deepening and the guardian's waking; a lush thing kindles slowly
''',
'''  bloom: [9, 22], // THE BLOOM: Bloomed at 9, Overblown at 22 — between the bracehold's deepening and the guardian's waking; a lush thing kindles slowly
  reach: [7, 17], // THE REACH: Level at 7, Crossed at 17 — between the thicket's kindling and the withe's falling; a level thing kindles at a measured pace
''')
w = rep(w, '''  bloom: ["Budded", "Bloomed", "Overblown"],
''',
'''  bloom: ["Budded", "Bloomed", "Overblown"],
  reach: ["Flat", "Level", "Crossed"],
''')
w = rep(w, '''  bloom: ["spit", "lunge", "guard"], // THE BLOOM: spit first, guard last — the last unused brace-free generic sequence; it opens at range and closes covered; all three verbs already exist
''',
'''  bloom: ["spit", "lunge", "guard"], // THE BLOOM: spit first, guard last — the last unused brace-free generic sequence; it opens at range and closes covered; all three verbs already exist
  reach: ["lunge", "spit", "guard"], // THE REACH: lunge first, spit second — the surface/flicker cycle reused (the brace-free space is exhausted; reuse is the cast's own precedent); its identity is its role and its range, not its cycle; all three verbs already exist
''')
w = rep(w, 'thicket: 5, withe: 6, bloom: 6 };', 'thicket: 5, withe: 6, bloom: 6, reach: 5 };')
# --- riseKind chain: Plain View branch after the bloom branch ---
w = rep(w, '''            : realmId === "orchid" && bloomRises(r.seed, sx, sy)
            ? "bloom" // THE BLOOM: an Orchid Flow scroll that would rise a surface thing rises a bloom instead when its hash says so (one in four — see bloomRises)
''',
'''            : realmId === "orchid" && bloomRises(r.seed, sx, sy)
            ? "bloom" // THE BLOOM: an Orchid Flow scroll that would rise a surface thing rises a bloom instead when its hash says so (one in four — see bloomRises)
            : realmId === "plain" && reachRises(r.seed, sx, sy)
            ? "reach" // THE REACH: a Plain View scroll that would rise a surface thing rises a reach instead when its hash says so (one in four — see reachRises)
''')
# --- generic hunt lists (bloom precedent: reach joins every generic list) ---
G = 'm.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom"'
GT = G + ' || m.kind === "reach"'
w = rep(w, f'if ({G}) {{\n        if ((m.reengageTicks || 0) > 0) {{', f'if ({GT}) {{\n        if ((m.reengageTicks || 0) > 0) {{')
w = rep(w, f'if (({G}) && !m.engaged && !heldOff && !guardOn &&', f'if (({GT}) && !m.engaged && !heldOff && !guardOn &&')
w = rep(w, f'if (({G}) && (m.engaged || m.aggro)) {{', f'if (({GT}) && (m.engaged || m.aggro)) {{')
w = rep(w, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom") || m.realmId !== player.realmId) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach") || m.realmId !== player.realmId) continue;')
w = rep(w, f'if ({G}) {{\n          if (m.hx === undefined)', f'if ({GT}) {{\n          if (m.hx === undefined)')
w = rep(w, f'if (m.alive && ({G}) && m.realmId === realmId) n++;', f'if (m.alive && ({GT}) && m.realmId === realmId) n++;')
w = rep(w, f'if (({G}) && m.engaged) this._disengage(m);', f'if (({GT}) && m.engaged) this._disengage(m);')
# --- SOLITARY assertions: reach in NO pack list, NO _noteSeen either way ---
assert 'm.kind === "reach") this._noteSeen' not in w and '"reach") this._noteSeen' not in w
assert w.count('o.kind !== "thicket")') == 2, "pack recipient lists must stay untouched (2)"
assert 'm.kind === "reach") for (const o' not in w
# --- spawn hp + role (STALKER only, stratum precedent) ---
w = rep(w, 'kind === "withe" ? 3 : kind === "bloom" ? 3 : kind === "surface" ? 3', 'kind === "withe" ? 3 : kind === "bloom" ? 3 : kind === "reach" ? 3 : kind === "surface" ? 3')
w = rep(w, '''        : kind === "bloom" ? "hunter" // THE BLOOM: always a hunter, never a stalker — it comes straight at the fox, alone in the lush
''',
'''        : kind === "bloom" ? "hunter" // THE BLOOM: always a hunter, never a stalker — it comes straight at the fox, alone in the lush
        : kind === "reach" ? "stalker" // THE REACH: always a stalker, never a hunter — it runs to cut the fox off, across the flat
''')
# --- visibility: phase 0 default — monsterVisible must NOT be extended ---
assert 'm.kind === "reach") return' not in w
assert 'if (m.kind === "bloom") return m.phase !== 2;' in w
# --- naming ternaries (braces / struck / morph): 3 dark-thing chains ---
n_dt = w.count(': m.kind === "bloom" ? "bloom" : "dark thing"}')
assert n_dt == 3, f"dark-thing ternary count {n_dt}"
w = w.replace(': m.kind === "bloom" ? "bloom" : "dark thing"}', ': m.kind === "bloom" ? "bloom" : m.kind === "reach" ? "reach" : "dark thing"}')
# --- scar list + inner ternary (carried scar names Plain View) ---
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe" || m.kind === "bloom" || m.kind === "reach") && m.nativeRealmId')
w = rep(w, ': m.kind === "bloom" ? "bloom" : "flicker"} rose in', ': m.kind === "bloom" ? "bloom" : m.kind === "reach" ? "reach" : "flicker"} rose in')
# --- spit range 9: extend the ternary on the withe precedent ---
w = rep(w, 'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe") ? 9 : 11;',
'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11; // THE REACH: its spit reaches only nine, like the husk\'s and the withe\'s — it must close and cross; the 10-11 band is safe footing against it')
# --- reachRises beside bloomRises ---
w = rep(w, '''export function bloomRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bloom|${sx},${sy}`) % 4 === 0;
}
''',
'''export function bloomRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bloom|${sx},${sy}`) % 4 === 0;
}

// THE REACH: whether a Plain View scroll rises a reach instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function reachRises(seed, sx, sy) {
  return kernels.hash(`${seed}|reach|${sx},${sy}`) % 4 === 0;
}
''')
save("world.js", w); print("world.js ok, reach mentions:", w.count("reach"))
g = load("game3.js")
# monsterHurt reach branch (after bloom, before undercut)
g = rep(g, '''    } else if (kind === "bloom") {
      // THE BLOOM: a soft petal tear and a sigh of scent — a bloom opening further as it breaks.
      this.tone(185, { type: "sawtooth", peak: 0.15, decay: 0.2, slide: -65 });
      this.noise({ peak: 0.2, decay: 0.22, freq: 1100, type: "highpass" });
    } else if (kind === "undercut") {
''',
'''    } else if (kind === "bloom") {
      // THE BLOOM: a soft petal tear and a sigh of scent — a bloom opening further as it breaks.
      this.tone(185, { type: "sawtooth", peak: 0.15, decay: 0.2, slide: -65 });
      this.noise({ peak: 0.2, decay: 0.22, freq: 1100, type: "highpass" });
    } else if (kind === "reach") {
      // THE REACH: a long low tearing rush — wind across dry grass, cut short as the crossing breaks.
      this.tone(160, { type: "sawtooth", peak: 0.17, decay: 0.2, slide: -80 });
      this.noise({ peak: 0.22, decay: 0.2, freq: 800, type: "highpass" });
    } else if (kind === "undercut") {
''')
# monsterMorph kind values (reach takes 152 / 640)
g = rep(g, 'kind === "bloom" ? 144 : kind === "flicker" ? 330 : 220',
'kind === "bloom" ? 144 : kind === "reach" ? 152 : kind === "flicker" ? 330 : 220')
g = rep(g, 'kind === "bloom" ? 580 : kind === "flicker" ? 1400 : 900',
'kind === "bloom" ? 580 : kind === "reach" ? 640 : kind === "flicker" ? 1400 : 900')
# shared eye pair: reach colour / flare (eyes forward at the leading end)
g = rep(g, ': kind === "bloom" ? 0xf0b8d8 : kind === "flicker" ? 0xe8ffff : 0xff7a00,',
': kind === "bloom" ? 0xf0b8d8 : kind === "reach" ? 0xe0d0a0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,')
g = rep(g, 'kind === "bloom" ? 1.45 : kind === "flicker" ? 3.2 : 2.4);',
'kind === "bloom" ? 1.45 : kind === "reach" ? 1.35 : kind === "flicker" ? 3.2 : 2.4);')
# buildMonsterMesh reach branch, after the bloom branch
anchor = '''  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
'''
g = rep(g, anchor, '''  }
  if (kind === "reach") {
    // THE REACH: a dark-thing body drawn long and low, stretched
    // level with the ground it crosses — it reads as one more long
    // shadow on the flat until it turns across your path; the
    // shared eye pair sits forward, at the leading end. NO
    // PointLight of its own — the husk owns the low light; this
    // thing owns the crossing.
    dark.color.set(0x100e08);
    body.scale.set(1.6, 0.45, 0.75);
    body.position.y = 0.45;
    const shadowShades = [0x1a160c, 0x211c10, 0x14110a, 0x262013];
    shadowShades.forEach((shade, i) => {
      const slabMat = mat(shade, 0x1f1808, 0.3);
      const slab = new THREE.Mesh(new THREE.BoxGeometry(0.5, 0.1, 0.6), slabMat);
      slab.position.set(-0.55 + i * 0.36, 0.62, (i % 2 === 0 ? 0.06 : -0.06));
      g.add(slab);
    });
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
''')
# MONSTER_INTROS + introKindKey
g = rep(g, '''  bloom: { name: "THE BLOOM", epithet: "a glimmer that learned the orchid — it blooms in view in the lushest ground and does not hide; its spit comes first at full range, so close on the lunge and strike early, never on its closing guard" },
''',
'''  bloom: { name: "THE BLOOM", epithet: "a glimmer that learned the orchid — it blooms in view in the lushest ground and does not hide; its spit comes first at full range, so close on the lunge and strike early, never on its closing guard" },
  reach: { name: "THE REACH", epithet: "a glimmer that learned the plain — it does not chase you, it crosses to where you are going; its spit reaches only nine, so the ten-pace band is safe footing, but never run a straight line on the flat" },
''')
g = rep(g, '''  if (kind === "bloom") return "bloom"; // THE BLOOM: its intro card fires under its own name
''',
'''  if (kind === "bloom") return "bloom"; // THE BLOOM: its intro card fires under its own name
  if (kind === "reach") return "reach"; // THE REACH: its intro card fires under its own name
''')
# rift-carry view lists x2 (carriable)
g = rep(g, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom") || m.realmId !== state.realm) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe" && m.kind !== "bloom" && m.kind !== "reach") || m.realmId !== state.realm) continue;', cnt=2)
save("game3.js", g); print("game3.js ok, reach mentions:", g.count("reach"))
t = load("test3.mjs")
t = rep(t, 'witheRises, bloomRises,', 'witheRises, bloomRises, reachRises,')
save("test3.mjs", t); print("test3.mjs import ok")
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
