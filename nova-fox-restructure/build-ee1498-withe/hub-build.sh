#!/bin/bash
set +e
cd ~/nf-repo || exit 9
test -d builds/demo96 && { echo "STOP demo96 exists"; exit 8; }
cp -a builds/demo95 builds/demo96 || exit 8
cd builds/demo96 || exit 9
python3 - <<'PY'
import pathlib
def load(n): return pathlib.Path(n).read_text()
def save(n,t): pathlib.Path(n).write_text(t)
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} != {cnt} for: {old[:110]}"
    return t.replace(old,new)
w = load("world.js")
# --- fight tables ---
w = rep(w, 'export const MONSTER_ACCEL = { surface: 1.0, flicker: 2.0, husk: 0.5, bracehold: 0.5, guardian: 1.0 };',
'export const MONSTER_ACCEL = { surface: 1.0, flicker: 2.0, husk: 0.5, bracehold: 0.5, guardian: 1.0, withe: 2.0 }; // THE WITHE: the flicker\'s spool value (2.0) on a continuously-moving hunter — no burst clock, no stop')
w = rep(w, '  thicket: [6, 16], // THE THICKET: Shaded at 6, Canopied at 16 — between the glimmer\'s quick kindling and the bracehold\'s slow deepening; its escalation is the pack in the canopy\n',
'  thicket: [6, 16], // THE THICKET: Shaded at 6, Canopied at 16 — between the glimmer\'s quick kindling and the bracehold\'s slow deepening; its escalation is the pack in the canopy\n  withe: [7, 18], // THE WITHE: Loosed at 7, Fallen at 18 — between the thicket\'s kindling and the bracehold\'s slow deepening; its escalation is tempo, not bulk\n')
w = rep(w, '  thicket: ["Shaded", "Canopied", "Crowned"],\n',
'  thicket: ["Shaded", "Canopied", "Crowned"],\n  withe: ["Hung", "Loosed", "Fallen"],\n')
w = rep(w, '  thicket: ["guard", "spit", "lunge"], // THE THICKET: guard first, spit second — the last unused generic sequence; all three verbs already exist\n',
'  thicket: ["guard", "spit", "lunge"], // THE THICKET: guard first, spit second — the last unused generic sequence; all three verbs already exist\n  withe: ["lunge", "guard", "spit"], // THE WITHE: lunge first, guard second — the only unused lunge-led generic sequence; all three verbs already exist\n')
w = rep(w, 'undercut: 5, stratum: 6, thicket: 5 };', 'undercut: 5, stratum: 6, thicket: 5, withe: 6 };')
# --- riseKind chain: Best Willow branch after the thicket branch ---
w = rep(w, '''            : realmId === "elven" && thicketRises(r.seed, sx, sy)
            ? "thicket" // THE THICKET: an Elven Path scroll that would rise a surface thing rises a thicket instead when its hash says so (one in four — see thicketRises)
''',
'''            : realmId === "elven" && thicketRises(r.seed, sx, sy)
            ? "thicket" // THE THICKET: an Elven Path scroll that would rise a surface thing rises a thicket instead when its hash says so (one in four — see thicketRises)
            : realmId === "willow" && witheRises(r.seed, sx, sy)
            ? "withe" // THE WITHE: a Best Willow scroll that would rise a surface thing rises a withe instead when its hash says so (one in four — see witheRises)
''')
# --- generic hunt lists (stratum precedent: withe joins every generic list) ---
G = 'm.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket"'
GT = G + ' || m.kind === "withe"'
w = rep(w, f'if ({G}) {{\n        if ((m.reengageTicks || 0) > 0) {{', f'if ({GT}) {{\n        if ((m.reengageTicks || 0) > 0) {{')
w = rep(w, f'if (({G}) && !m.engaged && !heldOff && !guardOn &&', f'if (({GT}) && !m.engaged && !heldOff && !guardOn &&')
w = rep(w, f'if (({G}) && (m.engaged || m.aggro)) {{', f'if (({GT}) && (m.engaged || m.aggro)) {{')
w = rep(w, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket") || m.realmId !== player.realmId) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe") || m.realmId !== player.realmId) continue;')
w = rep(w, f'if ({G}) {{\n          if (m.hx === undefined)', f'if ({GT}) {{\n          if (m.hx === undefined)')
w = rep(w, f'if (m.alive && ({G}) && m.realmId === realmId) n++;', f'if (m.alive && ({GT}) && m.realmId === realmId) n++;')
w = rep(w, f'if (({G}) && m.engaged) this._disengage(m);', f'if (({GT}) && m.engaged) this._disengage(m);')
# --- SOLITARY assertions: withe in NO pack list, NO _noteSeen either way ---
assert 'm.kind === "withe") this._noteSeen' not in w and '"withe") this._noteSeen' not in w
assert w.count('o.kind !== "thicket")') == 2, "pack recipient lists must stay untouched (2)"
# --- spawn hp + role ---
w = rep(w, 'kind === "stratum" ? 3 : kind === "thicket" ? 3 : kind === "surface" ? 3', 'kind === "stratum" ? 3 : kind === "thicket" ? 3 : kind === "withe" ? 3 : kind === "surface" ? 3')
w = rep(w, '''        : kind === "thicket" ? "hunter" // THE THICKET: always a hunter, never a stalker — it comes straight at the fox, and its kin come with it
''',
'''        : kind === "thicket" ? "hunter" // THE THICKET: always a hunter, never a stalker — it comes straight at the fox, and its kin come with it
        : kind === "withe" ? "hunter" // THE WITHE: always a hunter, never a stalker — it comes straight at the fox, alone in the strands
''')
# --- naming ternaries (braces / struck / morph): 3 dark-thing chains ---
n_dt = w.count(': m.kind === "thicket" ? "thicket" : "dark thing"}')
assert n_dt == 3, f"dark-thing ternary count {n_dt}"
w = w.replace(': m.kind === "thicket" ? "thicket" : "dark thing"}', ': m.kind === "thicket" ? "thicket" : m.kind === "withe" ? "withe" : "dark thing"}')
# --- scar list + inner ternary ---
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket" || m.kind === "withe") && m.nativeRealmId')
w = rep(w, ': m.kind === "thicket" ? "thicket" : "flicker"} rose in', ': m.kind === "thicket" ? "thicket" : m.kind === "withe" ? "withe" : "flicker"} rose in')
# --- spit range 9: extend the ternary to husk || withe ---
w = rep(w, 'const range = m.kind === "guardian" ? 12 : m.kind === "husk" ? 9 : 11;',
'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe") ? 9 : 11; // THE WITHE: its spit falls short like the husk\'s — range 9; the 10-11 band is safe footing against it')
# --- witheRises beside thicketRises ---
w = rep(w, '''export function thicketRises(seed, sx, sy) {
  return kernels.hash(`${seed}|thicket|${sx},${sy}`) % 4 === 0;
}
''',
'''export function thicketRises(seed, sx, sy) {
  return kernels.hash(`${seed}|thicket|${sx},${sy}`) % 4 === 0;
}

// THE WITHE: whether a Best Willow scroll rises a withe instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function witheRises(seed, sx, sy) {
  return kernels.hash(`${seed}|withe|${sx},${sy}`) % 4 === 0;
}
''')
save("world.js", w); print("world.js ok, withe mentions:", w.count("withe"))
g = load("game3.js")
# monsterHurt withe branch (before undercut, following the thicket precedent order)
g = rep(g, '''    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''',
'''    } else if (kind === "withe") {
      // THE WITHE: a soft strand-snap and sigh — a withe breaking, air through hanging strands.
      this.tone(150, { type: "sawtooth", peak: 0.16, decay: 0.2, slide: -55 });
      this.noise({ peak: 0.22, decay: 0.22, freq: 700, type: "highpass" });
    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''')
# monsterMorph kind values (thicket precedent: 112 / 460; withe takes 128 / 520)
g = rep(g, 'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "stratum" ? 104 : kind === "thicket" ? 112 : kind === "flicker" ? 330 : 220',
'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "stratum" ? 104 : kind === "thicket" ? 112 : kind === "withe" ? 128 : kind === "flicker" ? 330 : 220')
g = rep(g, 'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "stratum" ? 380 : kind === "thicket" ? 460 : kind === "flicker" ? 1400 : 900',
'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "stratum" ? 380 : kind === "thicket" ? 460 : kind === "withe" ? 520 : kind === "flicker" ? 1400 : 900')
# shared eye pair: withe colour / flare (eyes low in the strands)
g = rep(g, ': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "stratum" ? 0xc8d4e0 : kind === "thicket" ? 0xa8c686 : kind === "flicker" ? 0xe8ffff : 0xff7a00,',
': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "stratum" ? 0xc8d4e0 : kind === "thicket" ? 0xa8c686 : kind === "withe" ? 0xb8c8a0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,')
g = rep(g, 'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "stratum" ? 1.4 : kind === "thicket" ? 1.5 : kind === "flicker" ? 3.2 : 2.4);',
'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "stratum" ? 1.4 : kind === "thicket" ? 1.5 : kind === "withe" ? 1.3 : kind === "flicker" ? 3.2 : 2.4);')
# buildMonsterMesh withe branch, after the thicket branch
anchor = '''  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
'''
g = rep(g, anchor, '''  }
  if (kind === "withe") {
    // THE WITHE: a dark-thing body drawn out into long hanging
    // strands like willow withes — it reads as one more
    // strand-curtain until it moves; the shared eye pair sits low
    // in the strands. NO PointLight of its own — the husk owns the
    // low light; this thing owns the strands.
    dark.color.set(0x0c120a);
    body.scale.set(0.85, 1.1, 0.85);
    body.position.y = 0.95;
    const strandShades = [0x18220f, 0x1e2a13, 0x121a0b, 0x232f16, 0x1a2610, 0x151f0d];
    strandShades.forEach((shade, i) => {
      const strandMat = mat(shade, 0x101f08, 0.3);
      const len = 1.55 - (i % 3) * 0.22;
      const strand = new THREE.Mesh(new THREE.BoxGeometry(0.1, len, 0.1), strandMat);
      strand.position.set(-0.4 + i * 0.16, 1.62 - len / 2, (i % 2 === 0 ? 0.28 : -0.28));
      g.add(strand);
    });
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck
''')
# MONSTER_INTROS + introKindKey
g = rep(g, '  thicket: { name: "THE THICKET", epithet: "a glimmer that learned the thicket — it is never alone in the dense wood; its first beat is a guard, so close on the spit beat and strike true on the lunge" },\n',
'  thicket: { name: "THE THICKET", epithet: "a glimmer that learned the thicket — it is never alone in the dense wood; its first beat is a guard, so close on the spit beat and strike true on the lunge" },\n  withe: { name: "THE WITHE", epithet: "a glimmer that learned the willow — it hangs in the long strands and comes down them fast; its spit falls short, so stand off at ten paces and strike on the spit beat, never the guard" },\n')
g = rep(g, '  if (kind === "thicket") return "thicket"; // THE THICKET: its intro card fires under its own name\n',
'  if (kind === "thicket") return "thicket"; // THE THICKET: its intro card fires under its own name\n  if (kind === "withe") return "withe"; // THE WITHE: its intro card fires under its own name\n')
# rift-carry view lists x2 (carriable)
g = rep(g, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket") || m.realmId !== state.realm) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket" && m.kind !== "withe") || m.realmId !== state.realm) continue;', cnt=2)
save("game3.js", g); print("game3.js ok, withe mentions:", g.count("withe"))
t = load("test3.mjs")
t = rep(t, 'undercutRises, stratumRises, thicketRises,', 'undercutRises, stratumRises, thicketRises, witheRises,')
save("test3.mjs", t); print("test3.mjs import ok")
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
