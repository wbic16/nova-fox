#!/bin/bash
set +e
cd ~/nf-repo || exit 9
cp -a builds/demo91 builds/demo92 || exit 8
cd builds/demo92 || exit 9
python3 - <<'PY'
import pathlib
def load(n):
    return pathlib.Path(n).read_text()
def save(n,t):
    pathlib.Path(n).write_text(t)
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} for: {old[:100]}"
    return t.replace(old,new)

w = load("world.js")
# fight tables
w = rep(w, '  undercut: [4, 14],   // THE UNDERCUT: Carved at 4, Hollowed at 14 — the surface baseline; its escalation is the shared pack clock, not a slower private kindling\n',
'  undercut: [4, 14],   // THE UNDERCUT: Carved at 4, Hollowed at 14 — the surface baseline; its escalation is the shared pack clock, not a slower private kindling\n  stratum: [8, 20], // THE STRATUM: Layered at 8, Faulted at 20 — the bracehold\'s slower kindling; a strata thing deepens slowly\n')
w = rep(w, '  undercut: ["Scored", "Carved", "Hollowed"],\n',
'  undercut: ["Scored", "Carved", "Hollowed"],\n  stratum: ["Layered", "Faulted", "Sheer"],\n')
w = rep(w, '  undercut: ["spit", "guard", "lunge"], // THE UNDERCUT: spit first — its identity verb leads the cycle; all three verbs already exist\n',
'  undercut: ["spit", "guard", "lunge"], // THE UNDERCUT: spit first — its identity verb leads the cycle; all three verbs already exist\n  stratum: ["guard", "lunge", "spit"], // THE STRATUM: guard first — its identity verb leads the cycle; all three verbs already exist\n')
w = rep(w, 'undercut: 5 };', 'undercut: 5, stratum: 6 };')
assert 'stratum' not in w.split('MONSTER_ACCEL')[1].split('}')[0], "MONSTER_ACCEL must have no stratum entry"
# rise selection
w = rep(w, '''          : realmId === "delta" && undercutRises(r.seed, sx, sy)
            ? "undercut" // THE UNDERCUT: a Delta Wood scroll (the channel realm) that would rise a surface thing rises an undercut instead when its hash says so (one in four — see undercutRises)
''',
'''          : realmId === "delta" && undercutRises(r.seed, sx, sy)
            ? "undercut" // THE UNDERCUT: a Delta Wood scroll (the channel realm) that would rise a surface thing rises an undercut instead when its hash says so (one in four — see undercutRises)
            : realmId === "trust" && stratumRises(r.seed, sx, sy)
            ? "stratum" // THE STRATUM: a Trust Fall scroll that would rise a surface thing rises a stratum instead when its hash says so (one in four — see stratumRises)
''')
# generic hunt lists (NOT pack lists): reengage, engage, disengage-check, local count, reaper, login guard, realm cap
w = rep(w, 'if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") {\n        if ((m.reengageTicks || 0) > 0) {',
'if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") {\n        if ((m.reengageTicks || 0) > 0) {')
w = rep(w, 'if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && !m.engaged && !heldOff && !guardOn &&',
'if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") && !m.engaged && !heldOff && !guardOn &&')
w = rep(w, 'if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && (m.engaged || m.aggro)) {',
'if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") && (m.engaged || m.aggro)) {')
w = rep(w, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut") || m.realmId !== player.realmId) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum") || m.realmId !== player.realmId) continue;')
w = rep(w, 'if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") {\n          if (m.hx === undefined)',
'if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") {\n          if (m.hx === undefined)')
w = rep(w, 'if (m.alive && (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && m.realmId === realmId) n++;',
'if (m.alive && (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") && m.realmId === realmId) n++;')
w = rep(w, 'if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && m.engaged) this._disengage(m);',
'if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") && m.engaged) this._disengage(m);')
# spawn hp + role
w = rep(w, 'kind === "undercut" ? 3 : kind === "surface" ? 3', 'kind === "undercut" ? 3 : kind === "stratum" ? 3 : kind === "surface" ? 3')
w = rep(w, '''        : kind === "undercut" ? "hunter" // THE UNDERCUT: always a hunter, never a stalker — it comes straight at the fox
''',
'''        : kind === "undercut" ? "hunter" // THE UNDERCUT: always a hunter, never a stalker — it comes straight at the fox
        : kind === "stratum" ? "stalker" // THE STRATUM: always a stalker, never a hunter — it runs to cut the fox off
''')
# strike / scar / morph naming (shared guard glance: rearArc stays bracehold-only, untouched)
w = rep(w, ': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : "dark thing"} braces',
': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : "dark thing"} braces')
w = rep(w, ': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : "dark thing"} is struck',
': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : "dark thing"} is struck')
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut" || m.kind === "stratum") && m.nativeRealmId')
w = rep(w, ': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : "flicker"} rose in',
': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : "flicker"} rose in')
w = rep(w, ': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : "dark thing"} morphs',
': m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : m.kind === "stratum" ? "stratum" : "dark thing"} morphs')
# stratumRises beside undercutRises
w = rep(w, '''export function undercutRises(seed, sx, sy) {
  return kernels.hash(`${seed}|undercut|${sx},${sy}`) % 4 === 0;
}
''',
'''export function undercutRises(seed, sx, sy) {
  return kernels.hash(`${seed}|undercut|${sx},${sy}`) % 4 === 0;
}

// THE STRATUM: whether a Trust Fall scroll rises a stratum instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom.
export function stratumRises(seed, sx, sy) {
  return kernels.hash(`${seed}|stratum|${sx},${sy}`) % 4 === 0;
}
''')
save("world.js", w)
print("world.js ok, stratum mentions:", w.count("stratum"))

g = load("game3.js")
# hurt sound
g = rep(g, '''    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''',
'''    } else if (kind === "stratum") {
      // THE STRATUM: a dry layered crack — band splitting from band.
      this.tone(118, { type: "sawtooth", peak: 0.2, decay: 0.22, slide: -42 });
      this.noise({ peak: 0.24, decay: 0.18, freq: 420, type: "lowpass" });
    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
''')
g = rep(g, 'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "flicker" ? 330 : 220',
'kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "stratum" ? 104 : kind === "flicker" ? 330 : 220')
g = rep(g, 'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "flicker" ? 1400 : 900',
'kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "stratum" ? 380 : kind === "flicker" ? 1400 : 900')
# eyes
g = rep(g, ': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "flicker" ? 0xe8ffff : 0xff7a00,',
': kind === "husk" ? 0xff5a00 : kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "stratum" ? 0xc8d4e0 : kind === "flicker" ? 0xe8ffff : 0xff7a00,')
g = rep(g, 'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "flicker" ? 3.2 : 2.4);',
'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "stratum" ? 1.4 : kind === "flicker" ? 3.2 : 2.4);')
# mesh branch after undercut branch
anchor = '''    score.position.set(0, 0.62, 0.47);
    g.add(score);
  }
'''
g = rep(g, anchor, anchor + '''  if (kind === "stratum") {
    // THE STRATUM: a layered strata-slab body — stacked bands of
    // stone-flesh, each band a slightly different shade, eyes set
    // steady along the top band (the shared eye pair above). No
    // glow of its own and NO PointLight — the husk owns the low
    // light; this thing owns the bands.
    dark.color.set(0x11131a);
    body.scale.set(1.15, 0.9, 1.0); // a slab, wider than it is tall
    body.position.y = 0.82;
    const bandShades = [0x1a1d26, 0x232733, 0x171a21];
    bandShades.forEach((shade, i) => {
      const bandMat = mat(shade, 0x0a1020, 0.25);
      const band = new THREE.Mesh(new THREE.BoxGeometry(1.22 - i * 0.07, 0.16, 1.06 - i * 0.05), bandMat);
      band.position.y = 0.52 + i * 0.3;
      g.add(band);
    });
  }
''')
g = rep(g, '  undercut: { name: "THE UNDERCUT", epithet: "a glimmer that lives in the cut — its spit comes at you low, and its kin answer every blow" },\n',
'  undercut: { name: "THE UNDERCUT", epithet: "a glimmer that lives in the cut — its spit comes at you low, and its kin answer every blow" },\n  stratum: { name: "THE STRATUM", epithet: "a glimmer that learned the bands — it runs to where you are going, and its first beat is a guard; break its line, and strike on the unguarded beat" },\n')
g = rep(g, '  if (kind === "undercut") return "undercut"; // THE UNDERCUT: its intro card fires under its own name\n',
'  if (kind === "undercut") return "undercut"; // THE UNDERCUT: its intro card fires under its own name\n  if (kind === "stratum") return "stratum"; // THE STRATUM: its intro card fires under its own name\n')
# carriable in view: rift carry lists
g = rep(g, '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut") || m.realmId !== state.realm) continue;',
'(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut" && m.kind !== "stratum") || m.realmId !== state.realm) continue;', cnt=2)
save("game3.js", g)
print("game3.js ok, stratum mentions:", g.count("stratum"))

t = load("test3.mjs")
t = rep(t, 'braceholdRises, braceholdSteps, undercutRises,', 'braceholdRises, braceholdSteps, undercutRises, stratumRises,')
save("test3.mjs", t)
print("test3.mjs import ok")
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
