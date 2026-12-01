#!/bin/bash
set +e
cd ~/nf-repo || exit 9
test -d builds/demo94 && { echo "STOP demo94 exists"; exit 8; }
cp -a builds/demo93 builds/demo94 || exit 8
cd builds/demo94 || exit 9
python3 - <<'PY'
import pathlib
def load(n): return pathlib.Path(n).read_text()
def save(n,t): pathlib.Path(n).write_text(t)
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} != {cnt} for: {old[:110]}"
    return t.replace(old,new)
w = load("world.js")
w = rep(w, '  stratum: [8, 20], // THE STRATUM: Layered at 8, Faulted at 20 — the bracehold\'s slower kindling; a strata thing deepens slowly\n',
'  stratum: [8, 20], // THE STRATUM: Layered at 8, Faulted at 20 — the bracehold\'s slower kindling; a strata thing deepens slowly\n  thicket: [6, 16], // THE THICKET: Shaded at 6, Canopied at 16 — between the glimmer\'s quick kindling and the bracehold\'s slow deepening; its escalation is the pack in the canopy\n')
w = rep(w, '  stratum: ["Layered", "Faulted", "Sheer"],\n',
'  stratum: ["Layered", "Faulted", "Sheer"],\n  thicket: ["Shaded", "Canopied", "Crowned"],\n')
w = rep(w, '  stratum: ["guard", "lunge", "spit"], // THE STRATUM: guard first — its identity verb leads the cycle; all three verbs already exist\n',
'  stratum: ["guard", "lunge", "spit"], // THE STRATUM: guard first — its identity verb leads the cycle; all three verbs already exist\n  thicket: ["guard", "spit", "lunge"], // THE THICKET: guard first, spit second — the last unused generic sequence; all three verbs already exist\n')
w = rep(w, 'undercut: 5, stratum: 6 };', 'undercut: 5, stratum: 6, thicket: 5 };')
assert 'thicket' not in w.split('MONSTER_ACCEL')[1].split('}')[0], "MONSTER_ACCEL must have no thicket entry"
# rise chain
w = rep(w, '''            : realmId === "trust" && stratumRises(r.seed, sx, sy)
            ? "stratum" // THE STRATUM: a Trust Fall scroll that would rise a surface thing rises a stratum instead when its hash says so (one in four — see stratumRises)
''',
'''            : realmId === "trust" && stratumRises(r.seed, sx, sy)
            ? "stratum" // THE STRATUM: a Trust Fall scroll that would rise a surface thing rises a stratum instead when its hash says so (one in four — see stratumRises)
            : realmId === "elven" && thicketRises(r.seed, sx, sy)
            ? "thicket" // THE THICKET: an Elven Path scroll that would rise a surface thing rises a thicket instead when its hash says so (one in four — see thicketRises)
''')
GENERIC = 'm.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum"'
GENERIC_T = GENERIC + ' || m.kind === "thicket"'
# generic hunt lists: reengage, engage, disengage-check, reaper, login-guard share the positive list in distinct contexts; do them contextually
w = rep(w, f'if ({GENERIC}) {{\n        if ((m.reengageTicks || 0) > 0) {{', f'if ({GENERIC_T}) {{\n        if ((m.reengageTicks || 0) > 0) {{')
w = rep(w, f'if (({GENERIC}) && !m.engaged && !heldOff && !guardOn &&', f'if (({GENERIC_T}) && !m.engaged && !heldOff && !guardOn &&')
w = rep(w, f'if (({GENERIC}) && (m.engaged || m.aggro)) {{', f'if (({GENERIC_T}) && (m.engaged || m.aggro)) {{')
w = rep(w, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum") || m.realmId !== player.realmId) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket") || m.realmId !== player.realmId) continue;')
w = rep(w, f'if ({GENERIC}) {{\n          if (m.hx === undefined)', f'if ({GENERIC_T}) {{\n          if (m.hx === undefined)')
w = rep(w, f'if (m.alive && ({GENERIC}) && m.realmId === realmId) n++;', f'if (m.alive && ({GENERIC_T}) && m.realmId === realmId) n++;')
w = rep(w, f'if (({GENERIC}) && m.engaged) this._disengage(m);', f'if (({GENERIC_T}) && m.engaged) this._disengage(m);')
# PACK lists
w = rep(w, 'if (m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut") for (const o of this.monsters) {',
'if (m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut" || m.kind === "thicket") for (const o of this.monsters) {')
n_pack_recip = w.count('(o.kind !== "surface" && o.kind !== "flicker" && o.kind !== "undercut")')
assert n_pack_recip == 2, f"pack recipient count {n_pack_recip}"
w = w.replace('(o.kind !== "surface" && o.kind !== "flicker" && o.kind !== "undercut")', '(o.kind !== "surface" && o.kind !== "flicker" && o.kind !== "undercut" && o.kind !== "thicket")')
w = rep(w, '        if (m.kind === "undercut") this._noteSeen(m, pcx, pcy); // THE UNDERCUT shares the pack\'s memory exactly as a glimmer\n',
'        if (m.kind === "undercut") this._noteSeen(m, pcx, pcy); // THE UNDERCUT shares the pack\'s memory exactly as a glimmer\n        if (m.kind === "thicket") this._noteSeen(m, pcx, pcy); // THE THICKET shares the pack\'s memory exactly as a glimmer\n')
w = rep(w, '} else if ((m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut") && m.lastKnown &&',
'} else if ((m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut" || m.kind === "thicket") && m.lastKnown &&')
# spawn hp + role
w = rep(w, 'kind === "undercut" ? 3 : kind === "stratum" ? 3 : kind === "surface" ? 3', 'kind === "undercut" ? 3 : kind === "stratum" ? 3 : kind === "thicket" ? 3 : kind === "surface" ? 3')
w = rep(w, '''        : kind === "stratum" ? "stalker" // THE STRATUM: always a stalker, never a hunter — it runs to cut the fox off
''',
'''        : kind === "stratum" ? "stalker" // THE STRATUM: always a stalker, never a hunter — it runs to cut the fox off
        : kind === "thicket" ? "hunter" // THE THICKET: always a hunter, never a stalker — it comes straight at the fox, and its kin come with it
''')
# naming ternaries: dark-thing chains (braces / struck / morph)
n_dt = w.count(': m.kind === "stratum" ? "stratum" : "dark thing"}')
print("dark-thing ternary count:", n_dt)
w = w.replace(': m.kind === "stratum" ? "stratum" : "dark thing"}', ': m.kind === "stratum" ? "stratum" : m.kind === "thicket" ? "thicket" : "dark thing"}')
# scar list + inner ternary
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum" || m.kind === "thicket") && m.nativeRealmId')
w = rep(w, ': m.kind === "stratum" ? "stratum" : "flicker"} rose in', ': m.kind === "stratum" ? "stratum" : m.kind === "thicket" ? "thicket" : "flicker"} rose in')
# thicketRises beside stratumRises
w = rep(w, '''export function stratumRises(seed, sx, sy) {
  return kernels.hash(`${seed}|stratum|${sx},${sy}`) % 4 === 0;
}
''',
'''export function stratumRises(seed, sx, sy) {
  return kernels.hash(`${seed}|stratum|${sx},${sy}`) % 4 === 0;
}

// THE THICKET: whether an Elven Path scroll rises a thicket instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function thicketRises(seed, sx, sy) {
  return kernels.hash(`${seed}|thicket|${sx},${sy}`) % 4 === 0;
}
''')
save("world.js", w); print("world.js ok, thicket mentions:", w.count("thicket"))
g = load("game3.js")
g = rep(g, '''    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''',
'''    } else if (kind === "thicket") {
      // THE THICKET: a dry rustle and snap — stems parting, a stem breaking.
      this.tone(170, { type: "sawtooth", peak: 0.18, decay: 0.18, slide: -70 });
      this.noise({ peak: 0.26, decay: 0.2, freq: 900, type: "highpass" });
    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''')
g = rep(g, 'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "stratum" ? 104 : kind === "flicker" ? 330 : 220',
'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "stratum" ? 104 : kind === "thicket" ? 112 : kind === "flicker" ? 330 : 220')
g = rep(g, 'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "stratum" ? 380 : kind === "flicker" ? 1400 : 900',
'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "stratum" ? 380 : kind === "thicket" ? 460 : kind === "flicker" ? 1400 : 900')
g = rep(g, ': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "stratum" ? 0xc8d4e0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,',
': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "stratum" ? 0xc8d4e0 : kind === "thicket" ? 0xa8c686 : kind === "flicker" ? 0xe8ffff : 0xff7a00,')
g = rep(g, 'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "stratum" ? 1.4 : kind === "flicker" ? 3.2 : 2.4);',
'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "stratum" ? 1.4 : kind === "thicket" ? 1.5 : kind === "flicker" ? 3.2 : 2.4);')
anchor = '''      g.add(band);
    });
  }
'''
g = rep(g, anchor, anchor + '''  if (kind === "thicket") {
    // THE THICKET: a dark-thing body broken into close vertical
    // strokes like stems in a thicket — it reads as one more
    // stem-cluster until it moves; the shared eye pair sits low
    // in the stems. NO PointLight of its own — the husk owns the
    // low light; this thing owns the stems.
    dark.color.set(0x0a140c);
    body.scale.set(0.9, 1.05, 0.9);
    body.position.y = 0.9;
    const stemShades = [0x14200f, 0x1a2a12, 0x101a0b, 0x1e3016, 0x16240e];
    stemShades.forEach((shade, i) => {
      const stemMat = mat(shade, 0x0d1f08, 0.3);
      const stem = new THREE.Mesh(new THREE.BoxGeometry(0.14, 1.35 - (i % 3) * 0.18, 0.14), stemMat);
      stem.position.set(-0.36 + i * 0.18, 0.78, (i % 2 === 0 ? 0.3 : -0.3));
      g.add(stem);
    });
  }
''')
g = rep(g, '  stratum: { name: "THE STRATUM", epithet: "a glimmer that learned the bands — it runs to where you are going, and its first beat is a guard; break its line, and strike on the unguarded beat" },\n',
'  stratum: { name: "THE STRATUM", epithet: "a glimmer that learned the bands — it runs to where you are going, and its first beat is a guard; break its line, and strike on the unguarded beat" },\n  thicket: { name: "THE THICKET", epithet: "a glimmer that learned the thicket — it is never alone in the dense wood; its first beat is a guard, so close on the spit beat and strike true on the lunge" },\n')
g = rep(g, '  if (kind === "stratum") return "stratum"; // THE STRATUM: its intro card fires under its own name\n',
'  if (kind === "stratum") return "stratum"; // THE STRATUM: its intro card fires under its own name\n  if (kind === "thicket") return "thicket"; // THE THICKET: its intro card fires under its own name\n')
g = rep(g, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum") || m.realmId !== state.realm) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum" && m.kind !== "thicket") || m.realmId !== state.realm) continue;', cnt=2)
save("game3.js", g); print("game3.js ok, thicket mentions:", g.count("thicket"))
t = load("test3.mjs")
t = rep(t, 'undercutRises, stratumRises,', 'undercutRises, stratumRises, thicketRises,')
save("test3.mjs", t); print("test3.mjs import ok")
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
