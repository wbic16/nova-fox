#!/bin/bash
set +e
cd ~/nf-repo/builds/demo97 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
section = r'''
// --- THE BLOOM (monster stream, EE 1507 design) -----------------------------
{
  console.log("\n== THE BLOOM ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");

  check("bloom: the rise hash is deterministic on the scroll's identity",
    bloomRises("orchid-flow", 3, 5) === bloomRises("orchid-flow", 3, 5) &&
    bloomRises("orchid-flow", 3, 5) === (kernels.hash("orchid-flow|bloom|3,5") % 4 === 0) &&
    bloomRises("orchid-flow", 7, 2) === (kernels.hash("orchid-flow|bloom|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (bloomRises("orchid-flow", sx, sy)) rises++;
    check("bloom: the rise hash says so about one time in four (orchid-flow)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("orchid", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "bloom");
    check("bloom: blooms rise in Orchid Flow scrolls", us.length > 0, `blooms=${us.length}`);
    check("bloom: every scroll-open bloom in Orchid Flow stands where its scroll's hash says so",
      us.every((m) => m.realmId === "orchid" &&
        bloomRises("orchid-flow", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("bloom: Orchid Flow scrolls whose hash says no rise surface things, never blooms",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !bloomRises("orchid-flow", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sW = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sW.getScroll("willow", sx, sy);
    check("bloom: no bloom rises in Nova Prime or Best Willow",
      !sN.monsters.some((m) => m.kind === "bloom") &&
      !sW.monsters.some((m) => m.kind === "bloom"));
  }
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("orchid", 10, 10, "bloom");
    s.spawnMonster("orchid", 12, 10, "bloom");
    s.spawnMonster("orchid", 14, 10, "surface");
    check("bloom: the realm surface count counts blooms", s._realmSurfaceCount("orchid") === 3);
    const s2 = new Subspace();
    s2.getScroll("orchid", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("orchid", 200 + i, 200, "bloom");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("orchid", 7, 7);
    check("bloom: a realm full of blooms is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("orchid", 10, 10, "bloom");
    check("bloom: it rises with 3 hp, always a hunter (never a stalker)", u.hp === 3 && u.role === "hunter");
    check("bloom: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("bloom: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && s.strikeMonster(u) === false &&
      u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("orchid", 12, 12, "bloom");
    check("bloom: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }
  check("bloom: fight-clock tables — stages [9,22] Budded/Bloomed/Overblown, actions spit/lunge/guard, base 6",
    JSON.stringify(FIGHT_STAGE_TICKS.bloom) === JSON.stringify([9, 22]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.bloom) === JSON.stringify(["Budded", "Bloomed", "Overblown"]) &&
    JSON.stringify(MONSTER_ACTIONS.bloom) === JSON.stringify(["spit", "lunge", "guard"]) &&
    FIGHT_ACTION_BASE_TICKS.bloom === 6 &&
    monsterFightStage("bloom", 8) === 0 && monsterFightStage("bloom", 9) === 1 &&
    monsterFightStage("bloom", 22) === 2 &&
    monsterActionInterval("bloom", 0) === 6 && monsterActionInterval("bloom", 2) === 4);
  check("bloom: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut/stratum/thicket precedent)",
    MONSTER_ACCEL.bloom === undefined && monsterAccelFor({ kind: "bloom" }) === 1.0);
  check("bloom: the spit-range ternary is NOT extended — range 9 stays husk+withe's",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe") ? 9 : 11;'));
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("orchid", 10, 10, "bloom");
    const fox = { realmId: "orchid", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("bloom: its first fight action is the spit (spit leads the cycle)",
      evs.length >= 1 && evs[0].action === "spit",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 16; i++) s.tick(fox);
    check("bloom: it morphs on its fight clock — Overblown at 22 fight ticks",
      u.fightStage === 2 && u.fightTicks === 22, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("orchid", 10, 10, "bloom");
    s.tickCount = 100;
    u.actionSeq = 0; u.nextActionTick = 100;
    s._fightTick(u, 21, 10);
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("bloom: its spit reaches at range 11 (the standard range)", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 0; u.nextActionTick = 100;
    s._fightTick(u, 22, 10);
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("bloom: its spit does NOT reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }
  // Solitary: NO pack strike-share and NO pack memory in EITHER direction.
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("orchid", 12, 12, "bloom");
    const pal = s.spawnMonster("orchid", 15, 12, "surface");
    s.strikeMonster(u);
    check("bloom: striking a bloom wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("orchid", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("orchid", 12, 12, "surface");
    const u2 = s2.spawnMonster("orchid", 15, 12, "bloom");
    s2.strikeMonster(m2);
    check("bloom: a struck glimmer's pack call never reaches a bloom",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("orchid", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("orchid", 12, 12, "bloom");
    const kin = s3.spawnMonster("orchid", 15, 12, "bloom");
    s3.strikeMonster(u3);
    check("bloom: striking one bloom wakes no bloom kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("bloom: the pack's shared memory is NOT told to a bloom",
      u2.lastKnown === null && u2.mode === null);
    check("bloom: a bloom's sighting is never shared to the pack (no _noteSeen call-site names bloom)",
      !worldSrc.includes('m.kind === "bloom") this._noteSeen') &&
      !worldSrc.includes('"bloom") this._noteSeen'));
  }
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("orchid", 12, 12, "bloom");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("bloom: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("bloom: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("orchid", 20, 12, "bloom");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("bloom: a guarded REAR strike glances too (the shared rule — no frontal-only exception)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  const stageBloom = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "bloom");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("bloom: a hunter at normal pace — twelve cells in twelve ticks (the thicket hunter lane)",
    stageBloom(0) === 18, `gx=${stageBloom(0)}`);
  check("bloom: the snare reaches it at the standard factor — six cells in twelve ticks",
    stageBloom(999) === 24 && stageBloom(999) > stageBloom(0), `gx=${stageBloom(999)}`);
  check("bloom: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("bloom"));
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("orchid", 12, 12, "bloom");
    u.engaged = false;
    u.phase = 0;
    check("bloom: it shows on phase 0", s.monsterVisible(u) === true);
    u.phase = 1;
    check("bloom: it STAYS shown on phase 1 — visible phase!=2, like the husk", s.monsterVisible(u) === true);
    u.phase = 2;
    check("bloom: it is hidden only on phase 2 — visible phase!=2", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("orchid", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("orchid", 12, 12, "bloom");
    check("bloom: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("bloom: carrying never rewrites where it rose", u.nativeRealmId === "orchid");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("bloom: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("bloom: fallen abroad, its scar line names Orchid Flow as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Orchid Flow")));
  }
  check("bloom: the intro card stands under its own name",
    gameSrc.includes('bloom: { name: "THE BLOOM"') &&
    gameSrc.includes('if (kind === "bloom") return "bloom"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("bloom: its mesh is broad petal planes with NO PointLight of its own",
    gameSrc.includes('if (kind === "bloom")') &&
    gameSrc.includes("broad petal planes") &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "bloom")'), gameSrc.indexOf('if (kind === "bloom")') + 1400).includes("PointLight"));
}

'''
anchor = '''  check("withe: its mesh is hanging strands with NO PointLight of its own",
    gameSrc.includes('if (kind === "withe")') &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "withe")'), gameSrc.indexOf('if (kind === "withe")') + 1400).includes("PointLight"));
}
'''
assert t.count(anchor)==1, t.count(anchor)
t = t.replace(anchor, anchor + section)
p.write_text(t)
print("test3.mjs ok, bloom checks:", t.count('check("bloom:'))
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
