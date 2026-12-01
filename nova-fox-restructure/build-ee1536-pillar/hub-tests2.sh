#!/bin/bash
set +e
cd ~/nf-repo/builds/demo100 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
section = r'''
// --- THE PILLAR (monster stream, EE 1535 design) ---------------------------
{
  console.log("\n== THE PILLAR ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");

  check("pillar: the rise hash is deterministic on the scroll's identity",
    pillarRises("ni-knight", 3, 5) === pillarRises("ni-knight", 3, 5) &&
    pillarRises("ni-knight", 3, 5) === (kernels.hash("ni-knight|pillar|3,5") % 4 === 0) &&
    pillarRises("ni-knight", 7, 2) === (kernels.hash("ni-knight|pillar|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (pillarRises("ni-knight", sx, sy)) rises++;
    check("pillar: the rise hash says so about one time in four (ni-knight)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  // Rise-chain ordering pin: pillar branch BEFORE bracehold branch.
  check("pillar: the riseKind chain names pillarRises BEFORE braceholdRises (source ordering pin)",
    worldSrc.indexOf('realmId === "ni-knight" && pillarRises') >= 0 &&
    worldSrc.indexOf('realmId === "ni-knight" && pillarRises') < worldSrc.indexOf('(realmId === "ni-knight" || realmId === "logos") && braceholdRises'));
  {
    // Effective rates over the hash grid: Ni-Knight bracehold = P(!pillar && bracehold) ~ 3/16; Logos bracehold = P(bracehold) ~ 1/4.
    let nkBrace = 0, logosBrace = 0, nkPillar = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++) {
      const pil = pillarRises("ni-knight", sx, sy);
      if (pil) nkPillar++;
      if (!pil && braceholdRises("ni-knight", sx, sy)) nkBrace++;
      if (braceholdRises("logos-prime", sx, sy)) logosBrace++;
    }
    check("pillar: in Ni-Knight the bracehold's effective rise is 3/16 (pillar branch first, independent hash words)",
      nkBrace >= 24 && nkBrace <= 72, `nkBrace=${nkBrace}/256 pillar=${nkPillar}/256`);
    check("pillar: in Logos the bracehold's rise is unchanged at 1/4",
      logosBrace >= 32 && logosBrace <= 96, `logosBrace=${logosBrace}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("ni-knight", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "pillar");
    check("pillar: pillars rise in Ni-Knight scrolls", us.length > 0, `pillars=${us.length}`);
    check("pillar: every scroll-open pillar in Ni-Knight stands where its scroll's hash says so",
      us.every((m) => m.realmId === "ni-knight" &&
        pillarRises("ni-knight", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("pillar: Ni-Knight braceholds that rose stand where pillar said no and bracehold said yes (ordering in the live chain)",
      s.monsters.filter((m) => m.kind === "bracehold").every((m) =>
        !pillarRises("ni-knight", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N)) &&
        braceholdRises("ni-knight", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sL = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) sL.getScroll("logos", sx, sy);
    check("pillar: no pillar rises in Logos Prime (sole native to Ni-Knight), braceholds still rise there",
      !sL.monsters.some((m) => m.kind === "pillar") && sL.monsters.some((m) => m.kind === "bracehold"));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sW = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sW.getScroll("willow", sx, sy);
    check("pillar: no pillar rises in Nova Prime or Best Willow",
      !sN.monsters.some((m) => m.kind === "pillar") &&
      !sW.monsters.some((m) => m.kind === "pillar"));
  }
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("ni-knight", 10, 10, "pillar");
    s.spawnMonster("ni-knight", 12, 10, "pillar");
    s.spawnMonster("ni-knight", 14, 10, "surface");
    check("pillar: the realm surface count counts pillars", s._realmSurfaceCount("ni-knight") === 3);
    const s2 = new Subspace();
    s2.getScroll("ni-knight", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("ni-knight", 200 + i, 200, "pillar");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("ni-knight", 7, 7);
    check("pillar: a realm full of pillars is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 10, 10, "pillar");
    check("pillar: it rises with 3 hp, always a stalker (never a hunter)", u.hp === 3 && u.role === "stalker");
    check("pillar: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("pillar: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && s.strikeMonster(u) === false &&
      u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("ni-knight", 12, 12, "pillar");
    check("pillar: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }
  check("pillar: fight-clock tables — stages [10,20] Flagged/Posted/Pillared, actions guard/lunge/spit, base 6",
    JSON.stringify(FIGHT_STAGE_TICKS.pillar) === JSON.stringify([10, 20]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.pillar) === JSON.stringify(["Flagged", "Posted", "Pillared"]) &&
    JSON.stringify(MONSTER_ACTIONS.pillar) === JSON.stringify(["guard", "lunge", "spit"]) &&
    FIGHT_ACTION_BASE_TICKS.pillar === 6 &&
    monsterFightStage("pillar", 9) === 0 && monsterFightStage("pillar", 10) === 1 &&
    monsterFightStage("pillar", 20) === 2 &&
    monsterActionInterval("pillar", 0) === 6 && monsterActionInterval("pillar", 2) === 4);
  check("pillar: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut/stratum/thicket/bloom/reach/pale precedent)",
    MONSTER_ACCEL.pillar === undefined && monsterAccelFor({ kind: "pillar" }) === 1.0);
  check("pillar: the spit-range ternary is NOT extended — range 9 stays husk+withe+reach's; the pillar's spit is the standard 11",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;'));
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 10, 10, "pillar");
    const fox = { realmId: "ni-knight", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("pillar: its first fight action is the guard (guard leads the cycle — the post setting itself)",
      evs.length >= 1 && evs[0].action === "guard",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 14; i++) s.tick(fox);
    check("pillar: it morphs on its fight clock — Pillared at 20 fight ticks",
      u.fightStage === 2 && u.fightTicks === 20, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 10, 10, "pillar");
    s.tickCount = 100;
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 21, 10);
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("pillar: its spit reaches at range 11 (the standard range)", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 22, 10);
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("pillar: its spit does NOT reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }
  // Solitary: NO pack strike-share and NO pack memory in EITHER direction.
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 12, 12, "pillar");
    const pal = s.spawnMonster("ni-knight", 15, 12, "surface");
    s.strikeMonster(u);
    check("pillar: striking a pillar wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("ni-knight", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("ni-knight", 12, 12, "surface");
    const u2 = s2.spawnMonster("ni-knight", 15, 12, "pillar");
    s2.strikeMonster(m2);
    check("pillar: a struck glimmer's pack call never reaches a pillar",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("ni-knight", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("ni-knight", 12, 12, "pillar");
    const kin = s3.spawnMonster("ni-knight", 15, 12, "pillar");
    s3.strikeMonster(u3);
    check("pillar: striking one pillar wakes no pillar kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("pillar: the pack's shared memory is NOT told to a pillar",
      u2.lastKnown === null && u2.mode === null);
    check("pillar: a pillar's sighting is never shared to the pack (no _noteSeen call-site names pillar)",
      !worldSrc.includes('m.kind === "pillar") this._noteSeen') &&
      !worldSrc.includes('"pillar") this._noteSeen'));
  }
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 12, 12, "pillar");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("pillar: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("pillar: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("ni-knight", 20, 12, "pillar");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("pillar: a guarded REAR strike glances too (the shared rule — the frontal-only exception is the bracehold's alone)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  const stagePillar = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "pillar");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("pillar: a stalker at normal pace — it closes and presses at the fox's side in twelve ticks (the stratum/reach lane)",
    stagePillar(0) === 11, `gx=${stagePillar(0)}`);
  check("pillar: the snare reaches it at the standard factor — twelve cells in twelve ticks, short of the fox",
    stagePillar(999) === 18 && stagePillar(999) > stagePillar(0), `gx=${stagePillar(999)}`);
  check("pillar: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("pillar"));
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 12, 12, "pillar");
    u.engaged = false;
    u.phase = 0;
    check("pillar: it shows on phase 0", s.monsterVisible(u) === true);
    u.phase = 1;
    check("pillar: it STAYS shown on phase 1 — visible phase!=2, held in plain view among the pillars", s.monsterVisible(u) === true);
    u.phase = 2;
    check("pillar: it is hidden only on phase 2 — visible phase!=2", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 12, 12, "pillar");
    check("pillar: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("pillar: carrying never rewrites where it rose", u.nativeRealmId === "ni-knight");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("pillar: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("pillar: fallen abroad, its scar line names Ni-Knight as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Ni-Knight")));
  }
  check("pillar: the intro card stands under its own name",
    gameSrc.includes('pillar: { name: "THE PILLAR"') &&
    gameSrc.includes('if (kind === "pillar") return "pillar"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("pillar: its mesh is a tall narrow pillar body with capital and plinth and NO PointLight of its own",
    gameSrc.includes('if (kind === "pillar")') &&
    gameSrc.includes("tall and narrow") &&
    gameSrc.includes("body.scale.set(0.8, 1.45, 0.8)") &&
    gameSrc.includes("new THREE.BoxGeometry(1.0, 0.18, 1.0)") &&
    gameSrc.includes("new THREE.BoxGeometry(1.1, 0.16, 1.1)") &&
    !gameSrc.slice(gameSrc.indexOf("tall and narrow"), gameSrc.indexOf("tall and narrow") + 1600).includes("THREE.PointLight"));
}

'''
anchor = '''  check("pale: its mesh is a low wide flattened body with NO PointLight of its own",
    gameSrc.includes('if (kind === "pale")') &&
    gameSrc.includes("flattened and spread thin") &&
    gameSrc.includes("body.scale.set(1.35, 0.55, 1.1)") &&
    !gameSrc.slice(gameSrc.indexOf("flattened and spread thin"), gameSrc.indexOf("flattened and spread thin") + 1400).includes("THREE.PointLight"));
}
'''
assert t.count(anchor)==1, t.count(anchor)
t = t.replace(anchor, anchor + section)
p.write_text(t)
print("test3.mjs ok, pillar checks:", t.count('check("pillar:'))
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
wc -l test3.mjs
