#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "head_before=$(git rev-parse HEAD)"
if [ "$(git rev-parse HEAD)" != "d115c749dc85e56f16daef5686350e7c5c9846c1" ]; then echo "HEAD_MOVED_ABORT"; exit 1; fi
if [ -e builds/demo85 ]; then echo "DEMO85_EXISTS_ABORT"; exit 1; fi
cp -a builds/demo82 builds/demo85 || exit 1
echo "copied demo85"
cd builds/demo85 || exit 1
python3 - <<'PY'
import pathlib

def load(name):
    return pathlib.Path(name).read_text()

def save(name, src):
    pathlib.Path(name).write_text(src)

def rep(src, old, new, count=1):
    c = src.count(old)
    assert c == count, f"count {c} != {count} for: {old[:90]!r}"
    return src.replace(old, new)

# ================= world.js =================
w = load("world.js")
# fight-clock tables
w = rep(w, '  bracehold: [8, 20], // THE BRACEHOLD: Rooted at 8, Entrenched at 20 — slower to kindle than a flicker, faster than a husk',
'  bracehold: [8, 20], // THE BRACEHOLD: Rooted at 8, Entrenched at 20 — slower to kindle than a flicker, faster than a husk\n  undercut: [4, 14],   // THE UNDERCUT: Carved at 4, Hollowed at 14 — the surface baseline; its escalation is the shared pack clock, not a slower private kindling')
w = rep(w, '  bracehold: ["Settled", "Rooted", "Entrenched"],',
'  bracehold: ["Settled", "Rooted", "Entrenched"],\n  undercut: ["Scored", "Carved", "Hollowed"],')
w = rep(w, '  bracehold: ["brace", "spit", "lunge"], // THE BRACEHOLD: brace first — its identity verb leads the cycle; all three verbs already exist',
'  bracehold: ["brace", "spit", "lunge"], // THE BRACEHOLD: brace first — its identity verb leads the cycle; all three verbs already exist\n  undercut: ["spit", "guard", "lunge"], // THE UNDERCUT: spit first — its identity verb leads the cycle; all three verbs already exist')
w = rep(w, 'flicker: 5, bracehold: 6 };', 'flicker: 5, bracehold: 6, undercut: 5 };')
# rise-kind selection in _createScroll: delta branch before the bracehold branch
w = rep(w, '''          : (realmId === "ni-knight" || realmId === "logos") && braceholdRises(r.seed, sx, sy)''',
'''          : realmId === "delta" && undercutRises(r.seed, sx, sy)
            ? "undercut" // THE UNDERCUT: a Delta Wood scroll (the channel realm) that would rise a surface thing rises an undercut instead when its hash says so (one in four — see undercutRises)
            : (realmId === "ni-knight" || realmId === "logos") && braceholdRises(r.seed, sx, sy)''')
# spawnMonster hp + role
w = rep(w, 'kind === "bracehold" ? 4 : kind === "surface" ? 3',
'kind === "bracehold" ? 4 : kind === "undercut" ? 3 : kind === "surface" ? 3')
w = rep(w, ': kind === "bracehold" ? "hunter" // THE BRACEHOLD: always a hunter, never a stalker — it plants and comes straight at the fox',
': kind === "bracehold" ? "hunter" // THE BRACEHOLD: always a hunter, never a stalker — it plants and comes straight at the fox\n        : kind === "undercut" ? "hunter" // THE UNDERCUT: always a hunter, never a stalker — it comes straight at the fox')
# realm cap counts undercuts
w = rep(w, '(m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold") && m.realmId === realmId',
'(m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && m.realmId === realmId')
# _noteSeen recipients include undercut (pack memory told TO it)
w = rep(w, '''      if (o === m || !o.alive || (o.kind !== "surface" && o.kind !== "flicker") ||
          o.realmId !== m.realmId) continue;''',
'''      if (o === m || !o.alive || (o.kind !== "surface" && o.kind !== "flicker" && o.kind !== "undercut") ||
          o.realmId !== m.realmId) continue;''')
# strikeMonster pack share: striker kind + recipient kinds
w = rep(w, 'if (m.kind === "surface" || m.kind === "flicker") for (const o of this.monsters) {',
'if (m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut") for (const o of this.monsters) {')
w = rep(w, '''          if (o === m || !o.alive || (o.kind !== "surface" && o.kind !== "flicker") ||
              o.realmId !== m.realmId) continue;''',
'''          if (o === m || !o.alive || (o.kind !== "surface" && o.kind !== "flicker" && o.kind !== "undercut") ||
              o.realmId !== m.realmId) continue;''')
# naming: guard/strike/morph logs name the undercut
w = w.replace('m.kind === "bracehold" ? "bracehold" : "dark thing"',
              'm.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : "dark thing"')
print("naming replacements done, undercut mentions so far:", w.count("undercut"))
# scar: carried undercut's scar names its native realm
w = rep(w, '(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold") && m.nativeRealmId',
'(m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && m.nativeRealmId')
w = rep(w, 'm.kind === "husk" ? "cinder husk" : m.kind === "bracehold" ? "bracehold" : "flicker"',
'm.kind === "husk" ? "cinder husk" : m.kind === "bracehold" ? "bracehold" : m.kind === "undercut" ? "undercut" : "flicker"')
# engage list
w = rep(w, '(m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold") && !m.engaged && !heldOff && !guardOn',
'(m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && !m.engaged && !heldOff && !guardOn')
# reengage / disengage / armLoginGuard lists (surface/husk/bracehold triples)
c3 = w.count('(m.kind === "surface" || m.kind === "husk" || m.kind === "bracehold")')
print("surface/husk/bracehold triple count:", c3)
assert c3 == 3, c3
w = w.replace('(m.kind === "surface" || m.kind === "husk" || m.kind === "bracehold")',
              '(m.kind === "surface" || m.kind === "husk" || m.kind === "bracehold" || m.kind === "undercut")')
# pack memory call site: PRESERVE the pinned surface/flicker line verbatim; add a separate undercut line
w = rep(w, '        if (m.kind === "surface" || m.kind === "flicker") this._noteSeen(m, pcx, pcy); // THE FLICKER shares the pack\'s memory exactly as a glimmer',
'        if (m.kind === "surface" || m.kind === "flicker") this._noteSeen(m, pcx, pcy); // THE FLICKER shares the pack\'s memory exactly as a glimmer\n        if (m.kind === "undercut") this._noteSeen(m, pcx, pcy); // THE UNDERCUT shares the pack\'s memory exactly as a glimmer')
# cold-trail search branch includes undercut (falls into the surface search path)
w = rep(w, '} else if ((m.kind === "surface" || m.kind === "flicker") && m.lastKnown &&',
'} else if ((m.kind === "surface" || m.kind === "flicker" || m.kind === "undercut") && m.lastKnown &&')
# local rise count + reaping lists
w = rep(w, 'if (!m.alive || (m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold") || m.realmId !== player.realmId) continue;',
'if (!m.alive || (m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut") || m.realmId !== player.realmId) continue;')
w = rep(w, 'if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold") {\n          if (m.hx === undefined)',
'if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") {\n          if (m.hx === undefined)')
# undercutRises beside braceholdRises
w = rep(w, '''export function braceholdRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bracehold|${sx},${sy}`) % 4 === 0;
}''',
'''export function braceholdRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bracehold|${sx},${sy}`) % 4 === 0;
}

// THE UNDERCUT: whether a Delta Wood scroll rises an undercut
// instead of a surface thing — one in four, hashed on the scroll's
// own identity, exactly the huskRises idiom.
export function undercutRises(seed, sx, sy) {
  return kernels.hash(`${seed}|undercut|${sx},${sy}`) % 4 === 0;
}''')
save("world.js", w)
print("world.js ok, undercut mentions:", w.count("undercut"))

# ================= game3.js =================
g = load("game3.js")
# monsterHurt branch
g = rep(g, '''    } else if (kind === "husk") {
      this.noise({ peak: 0.3, decay: 0.2, freq: 260, type: "lowpass" });''',
'''    } else if (kind === "undercut") {
      // THE UNDERCUT: a low wet scrape — the cut answering back.
      this.tone(140, { type: "sawtooth", peak: 0.2, decay: 0.2, slide: -60 });
      this.noise({ peak: 0.22, decay: 0.16, freq: 500, type: "lowpass" });
    } else if (kind === "husk") {
      this.noise({ peak: 0.3, decay: 0.2, freq: 260, type: "lowpass" });''')
# monsterMorph tones
g = rep(g, 'kind === "husk" ? 110 : kind === "bracehold" ? 82 : kind === "flicker" ? 330 : 220',
'kind === "husk" ? 110 : kind === "bracehold" ? 82 : kind === "undercut" ? 96 : kind === "flicker" ? 330 : 220')
g = rep(g, 'kind === "husk" ? 300 : kind === "bracehold" ? 220 : kind === "flicker" ? 1400 : 900',
'kind === "husk" ? 300 : kind === "bracehold" ? 220 : kind === "undercut" ? 350 : kind === "flicker" ? 1400 : 900')
# eye color + intensity
g = rep(g, 'kind === "bracehold" ? 0xffd27a : kind === "flicker" ? 0xe8ffff : 0xff7a00',
'kind === "bracehold" ? 0xffd27a : kind === "undercut" ? 0xd8e2c8 : kind === "flicker" ? 0xe8ffff : 0xff7a00')
g = rep(g, 'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "flicker" ? 3.2 : 2.4',
'kind === "husk" ? 1.2 : kind === "bracehold" ? 1.0 : kind === "undercut" ? 1.6 : kind === "flicker" ? 3.2 : 2.4')
# buildMonsterMesh kind branch, before the EE 1023 true-colors block
g = rep(g, '  // EE 1023 (item 3): each material\'s true colors, kept so a struck',
'''  if (kind === "undercut") {
    // THE UNDERCUT: a long, low dark-thing hugging the channel bed —
    // the body stretched long and sunk low, a pale scored line along
    // its flank at the carve's depth, eyes set just above the bed's
    // edge. No PointLight of its own — the husk owns the low light;
    // this thing owns the cut.
    g.scale.setScalar(0.95);
    dark.color.set(0x0a0f14);
    body.scale.set(1.6, 0.55, 0.9); // long and low
    body.position.y = 0.55;
    const scoreMat = mat(0x2a2f28, 0xcfd8c2, 0.8);
    const score = new THREE.Mesh(new THREE.BoxGeometry(1.5, 0.06, 0.05), scoreMat);
    score.position.set(0, 0.62, 0.47);
    g.add(score);
  }
  // EE 1023 (item 3): each material's true colors, kept so a struck''')
# MONSTER_INTROS entry
g = rep(g, '  bracehold: { name: "THE BRACEHOLD", epithet: "a glimmer that holds its ground — never strike it from the front while it is set; circle behind it, or strike on the unbraced beat" },',
'  bracehold: { name: "THE BRACEHOLD", epithet: "a glimmer that holds its ground — never strike it from the front while it is set; circle behind it, or strike on the unbraced beat" },\n  undercut: { name: "THE UNDERCUT", epithet: "a glimmer that lives in the cut — its spit comes at you low, and its kin answer every blow" },')
# introKindKey
g = rep(g, '  if (kind === "bracehold") return "bracehold"; // THE BRACEHOLD: its intro card fires under its own name',
'  if (kind === "bracehold") return "bracehold"; // THE BRACEHOLD: its intro card fires under its own name\n  if (kind === "undercut") return "undercut"; // THE UNDERCUT: its intro card fires under its own name')
# rift-carry view lists (computeCarried + blunder-cross): undercut is carriable in the view too
c2 = g.count('(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold")')
print("game3 carry-list count:", c2)
assert c2 == 2, c2
g = g.replace('(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold")',
              '(m.kind !== "surface" && m.kind !== "husk" && m.kind !== "flicker" && m.kind !== "bracehold" && m.kind !== "undercut")')
save("game3.js", g)
print("game3.js ok, undercut mentions:", g.count("undercut"))

# ================= test3.mjs =================
t = load("test3.mjs")
t = rep(t, 'huskRises, flickerRises, braceholdRises, braceholdSteps,',
'huskRises, flickerRises, braceholdRises, braceholdSteps, undercutRises,')
section = r'''
// --- THE UNDERCUT (monster stream, EE 1431 design) --------------------------
{
  console.log("\n== THE UNDERCUT ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");

  // The spawn rule: one in four, hashed on the scroll's own identity.
  check("undercut: the rise hash is deterministic on the scroll's identity",
    undercutRises("delta-wood", 3, 5) === undercutRises("delta-wood", 3, 5) &&
    undercutRises("delta-wood", 3, 5) === (kernels.hash("delta-wood|undercut|3,5") % 4 === 0) &&
    undercutRises("delta-wood", 7, 2) === (kernels.hash("delta-wood|undercut|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (undercutRises("delta-wood", sx, sy)) rises++;
    check("undercut: the rise hash says so about one time in four (delta-wood)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }

  // Scroll-open spawning: undercuts rise only in Delta Wood, and
  // only where the hash says so.
  {
    const s = new Subspace();
    for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("delta", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "undercut");
    check("undercut: undercuts rise in Delta Wood scrolls", us.length > 0, `undercuts=${us.length}`);
    check("undercut: every scroll-open undercut in Delta Wood stands where its scroll's hash says so",
      us.every((m) => m.realmId === "delta" &&
        undercutRises("delta-wood", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("undercut: Delta Wood scrolls whose hash says no rise surface things, never undercuts",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !undercutRises("delta-wood", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sA = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sA.getScroll("ashfall", sx, sy);
    check("undercut: no undercut rises in Nova Prime or Ashfall",
      !sN.monsters.some((m) => m.kind === "undercut") &&
      !sA.monsters.some((m) => m.kind === "undercut"));
  }

  // The realm cap counts undercuts exactly as surface things.
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("delta", 10, 10, "undercut");
    s.spawnMonster("delta", 12, 10, "undercut");
    s.spawnMonster("delta", 14, 10, "surface");
    check("undercut: the realm surface count counts undercuts", s._realmSurfaceCount("delta") === 3);
    const s2 = new Subspace();
    s2.getScroll("delta", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("delta", 200 + i, 200, "undercut");
      u.engaged = true; // engaged things never sink — the realm stays full
    }
    const before = s2.monsters.length;
    s2.getScroll("delta", 7, 7); // a fresh scroll that would otherwise rise one
    check("undercut: a realm full of undercuts is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }

  // The body: hp 3 (the glimmer's count — the pack, not the body,
  // is the threat), always a hunter.
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 10, 10, "undercut");
    check("undercut: it rises with 3 hp, always a hunter", u.hp === 3 && u.role === "hunter");
    check("undercut: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("undercut: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && s.strikeMonster(u) === false &&
      u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("delta", 12, 12, "undercut");
    check("undercut: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }

  // Fight clock: stages [4,14] Scored/Carved/Hollowed, actions
  // spit/guard/lunge (spit first), base 5, spit range 11.
  check("undercut: fight-clock tables — stages [4,14] Scored/Carved/Hollowed, actions spit/guard/lunge, base 5",
    JSON.stringify(FIGHT_STAGE_TICKS.undercut) === JSON.stringify([4, 14]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.undercut) === JSON.stringify(["Scored", "Carved", "Hollowed"]) &&
    JSON.stringify(MONSTER_ACTIONS.undercut) === JSON.stringify(["spit", "guard", "lunge"]) &&
    FIGHT_ACTION_BASE_TICKS.undercut === 5 &&
    monsterFightStage("undercut", 3) === 0 && monsterFightStage("undercut", 4) === 1 &&
    monsterFightStage("undercut", 14) === 2 &&
    monsterActionInterval("undercut", 0) === 5 && monsterActionInterval("undercut", 2) === 3);
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 10, 10, "undercut");
    const fox = { realmId: "delta", bx: 21, bz: 21 };
    for (let i = 0; i < 5; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("undercut: its first fight action is the spit (spit leads the cycle)",
      evs.length >= 1 && evs[0].action === "spit",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 9; i++) s.tick(fox);
    check("undercut: it morphs on its fight clock — Hollowed at 14 fight ticks",
      u.fightStage === 2 && u.fightTicks === 14, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    // Spit range, read straight off the fight clock: 11 reaches, 12 does not.
    const s = new Subspace();
    s.getScroll("delta", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 10, 10, "undercut");
    s.tickCount = 100;
    u.actionSeq = 0; u.nextActionTick = 100;
    s._fightTick(u, 21, 10); // the fox 11 cells east — inside spit range
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("undercut: its spit reaches at range 11", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 0; u.nextActionTick = 100;
    s._fightTick(u, 22, 10); // the fox 12 cells east — beyond spit range
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("undercut: its spit does not reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }

  // A pack kind, like surface and flicker: strike share and shared
  // memory in BOTH directions.
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 12, 12, "undercut");
    const pal = s.spawnMonster("delta", 15, 12, "surface");
    s.strikeMonster(u);
    check("undercut: striking an undercut wakes the pack, as a glimmer's blow does",
      u.aggro === true && pal.aggro === true && pal.engaged === true);
    const s2 = new Subspace();
    s2.getScroll("delta", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("delta", 12, 12, "surface");
    const u2 = s2.spawnMonster("delta", 15, 12, "undercut");
    s2.strikeMonster(m2);
    check("undercut: a struck glimmer's pack call wakes the undercut",
      m2.aggro === true && u2.aggro === true && u2.engaged === true);
    const s3 = new Subspace();
    s3.getScroll("delta", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("delta", 12, 12, "undercut");
    const kin = s3.spawnMonster("delta", 15, 12, "undercut");
    s3.strikeMonster(u3);
    check("undercut: striking one undercut wakes its undercut kin",
      u3.aggro === true && kin.aggro === true && kin.engaged === true);
    s2._noteSeen(m2, 12, 12);
    check("undercut: the pack's shared memory is told to an undercut",
      u2.lastKnown !== null && u2.mode !== null);
    const s4 = new Subspace();
    s4.getScroll("delta", 0, 0);
    s4.monsters.length = 0;
    const u4 = s4.spawnMonster("delta", 12, 12, "undercut");
    const pal4 = s4.spawnMonster("delta", 15, 12, "surface");
    s4._noteSeen(u4, 12, 12);
    check("undercut: an undercut's sighting is shared to the pack",
      pal4.lastKnown !== null);
  }

  // Guard glance on the SHARED rule: one landed strike glances off
  // a guarded undercut from any side — no frontal-only exception
  // (that exception is the bracehold's alone).
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 12, 12, "undercut");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("undercut: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("undercut: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("delta", 20, 12, "undercut");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("undercut: a guarded REAR strike glances too (the shared rule — no frontal-only exception)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }

  // A hunter at normal pace, and it HEARS the flute at the standard
  // factor: the P-4 stage, restaged in Delta Wood.
  const stageUndercut = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "undercut");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 }); // the fox at cell (10, 10)
    return m.gx;
  };
  check("undercut: a hunter at normal pace — twelve cells in twelve ticks (no half-step, no burst)",
    stageUndercut(0) === 18, `gx=${stageUndercut(0)}`);
  check("undercut: the snare reaches it at the standard factor — six cells in twelve ticks",
    stageUndercut(999) === 24 && stageUndercut(999) > stageUndercut(0), `gx=${stageUndercut(999)}`);
  check("undercut: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("undercut"));

  // Visible phase 0, like surface: shown only on phase 0 while unengaged.
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 12, 12, "undercut");
    u.engaged = false;
    u.phase = 0;
    check("undercut: it shows on phase 0, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("undercut: it is hidden on phase 1, like a glimmer", s.monsterVisible(u) === false);
    u.phase = 2;
    check("undercut: it is hidden on phase 2, like a glimmer", s.monsterVisible(u) === false);
  }

  // Carriable, nativeness kept; the scar, and only the scar — a
  // carried undercut's scar names Delta Wood.
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 12, 12, "undercut");
    check("undercut: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("undercut: carrying never rewrites where it rose", u.nativeRealmId === "delta");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("undercut: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("undercut: fallen abroad, its scar line names Delta Wood as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Delta Wood")));
  }

  // The intro card fires under its own name (view source pins).
  check("undercut: the intro card stands under its own name",
    gameSrc.includes('undercut: { name: "THE UNDERCUT"') &&
    gameSrc.includes('if (kind === "undercut") return "undercut"') &&
    gameSrc.includes("buildMonsterMesh"));
}
'''
anchor = '''  check("bracehold: the intro card stands under its own name",
    gameSrc.includes('bracehold: { name: "THE BRACEHOLD"') &&
    gameSrc.includes('if (kind === "bracehold") return "bracehold"') &&
    gameSrc.includes("buildMonsterMesh"));
}'''
t = rep(t, anchor, anchor + "\n" + section)
save("test3.mjs", t)
print("test3.mjs ok, undercut mentions:", t.count("undercut"))
PY
echo "py_exit=$?"
node --check world.js && echo "check_world=OK"
node --check game3.js && echo "check_game3=OK"
node --check test3.mjs && echo "check_test3=OK"
