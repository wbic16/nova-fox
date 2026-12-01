// --- THE MESA (monster stream, EE 1584 design) -----------------------------
{
  console.log("\n== THE MESA ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");

  check("mesa: the rise hash is deterministic on the scroll's identity",
    mesaRises("logos", 3, 5) === mesaRises("logos", 3, 5) &&
    mesaRises("logos", 3, 5) === (kernels.hash("logos|mesa|3,5") % 4 === 0) &&
    mesaRises("logos", 7, 2) === (kernels.hash("logos|mesa|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (mesaRises("logos", sx, sy)) rises++;
    check("mesa: the rise hash says so about one time in four (logos)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  // Rise-chain ordering pin: mesa branch BEFORE bracehold branch (Logos).
  check("mesa: the riseKind chain names mesaRises BEFORE braceholdRises (source ordering pin)",
    worldSrc.indexOf('realmId === "logos" && mesaRises') >= 0 &&
    worldSrc.indexOf('realmId === "logos" && mesaRises') < worldSrc.indexOf('(realmId === "ni-knight" || realmId === "logos") && braceholdRises'));
  {
    // Effective rates over the hash grid: Logos bracehold = P(!mesa && bracehold) ~ 3/16; Ni-Knight bracehold = P(!pillar && bracehold) ~ 3/16 (unchanged by mesa).
    let logosBrace = 0, logosMesa = 0, nkBrace = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++) {
      const me = mesaRises("logos", sx, sy);
      if (me) logosMesa++;
      if (!me && braceholdRises("logos", sx, sy)) logosBrace++;
      if (!pillarRises("ni-knight", sx, sy) && braceholdRises("ni-knight", sx, sy)) nkBrace++;
    }
    check("mesa: in Logos the bracehold's effective rise is 3/16 (mesa branch first, independent hash words)",
      logosBrace >= 24 && logosBrace <= 72, `logosBrace=${logosBrace}/256 mesa=${logosMesa}/256`);
    check("mesa: in Ni-Knight the bracehold's effective rise is unchanged at 3/16 (pillar branch first, mesa never consulted there)",
      nkBrace >= 24 && nkBrace <= 72, `nkBrace=${nkBrace}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("logos", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "mesa");
    check("mesa: mesas rise in Logos Prime scrolls", us.length > 0, `mesas=${us.length}`);
    check("mesa: every scroll-open mesa in Logos stands where its scroll's hash says so",
      us.every((m) => m.realmId === "logos" &&
        mesaRises("logos", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("mesa: Logos braceholds that rose stand where mesa said no and bracehold said yes (ordering in the live chain)",
      s.monsters.filter((m) => m.kind === "bracehold").every((m) =>
        !mesaRises("logos", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N)) &&
        braceholdRises("logos", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sK = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) sK.getScroll("ni-knight", sx, sy);
    check("mesa: no mesa rises in Ni-Knight (sole native to Logos), pillars and braceholds still rise there",
      !sK.monsters.some((m) => m.kind === "mesa") && sK.monsters.some((m) => m.kind === "pillar"));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sW = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sW.getScroll("willow", sx, sy);
    check("mesa: no mesa rises in Nova Prime or Best Willow",
      !sN.monsters.some((m) => m.kind === "mesa") &&
      !sW.monsters.some((m) => m.kind === "mesa"));
  }
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("logos", 10, 10, "mesa");
    s.spawnMonster("logos", 12, 10, "mesa");
    s.spawnMonster("logos", 14, 10, "surface");
    check("mesa: the realm surface count counts mesas", s._realmSurfaceCount("logos") === 3);
    const s2 = new Subspace();
    s2.getScroll("logos", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("logos", 200 + i, 200, "mesa");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("logos", 7, 7);
    check("mesa: a realm full of mesas is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("logos", 10, 10, "mesa");
    check("mesa: it rises with 2 hp, always a hunter (never a stalker)", u.hp === 2 && u.role === "hunter");
    check("mesa: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("mesa: one bare strike holds, the second fells it (sword x2)",
      s.strikeMonster(u) === false && u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("logos", 12, 12, "mesa");
    check("mesa: one Star Lance strike (damage 2, landed as two strikes) fells it (lance x1)",
      s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }
  check("mesa: fight-clock tables — stages [8,18] Sanded/Stepped/Tabled, actions guard/lunge/spit, base 6",
    JSON.stringify(FIGHT_STAGE_TICKS.mesa) === JSON.stringify([8, 18]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.mesa) === JSON.stringify(["Sanded", "Stepped", "Tabled"]) &&
    JSON.stringify(MONSTER_ACTIONS.mesa) === JSON.stringify(["guard", "lunge", "spit"]) &&
    FIGHT_ACTION_BASE_TICKS.mesa === 6 &&
    monsterFightStage("mesa", 7) === 0 && monsterFightStage("mesa", 8) === 1 &&
    monsterFightStage("mesa", 18) === 2 &&
    monsterActionInterval("mesa", 0) === 6 && monsterActionInterval("mesa", 2) === 4);
  check("mesa: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut/stratum/thicket/bloom/reach/pale/pillar precedent)",
    MONSTER_ACCEL.mesa === undefined && monsterAccelFor({ kind: "mesa" }) === 1.0);
  check("mesa: the spit-range ternary IS extended — range 9 is husk+withe+reach+mesa's (the reach precedent)",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach" || m.kind === "mesa") ? 9 : 11;'));
  check("mesa: NO monsterVisible branch of its own — the default phase-0 visibility (source pin)",
    !worldSrc.includes('m.kind === "mesa") return'));
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("logos", 10, 10, "mesa");
    const fox = { realmId: "logos", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("mesa: its first fight action is the guard (guard leads the cycle — the table setting its cap)",
      evs.length >= 1 && evs[0].action === "guard",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 12; i++) s.tick(fox);
    check("mesa: it morphs on its fight clock — Tabled at 18 fight ticks",
      u.fightStage === 2 && u.fightTicks === 18, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("logos", 10, 10, "mesa");
    s.tickCount = 100;
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 19, 10);
    const evs9 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("mesa: its spit reaches at range 9 (the short spit of stepped ground)", evs9.length === 1 && evs9[0].damage === 1,
      `evs=${JSON.stringify(evs9)}`);
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 20, 10);
    const evs10 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("mesa: its spit does NOT reach at range 10 — the ten-pace band is safe footing", evs10.length === 0,
      `evs=${JSON.stringify(evs10)}`);
  }
  // Solitary: NO pack strike-share and NO pack memory in EITHER direction.
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("logos", 12, 12, "mesa");
    const pal = s.spawnMonster("logos", 15, 12, "surface");
    s.strikeMonster(u);
    check("mesa: striking a mesa wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("logos", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("logos", 12, 12, "surface");
    const u2 = s2.spawnMonster("logos", 15, 12, "mesa");
    s2.strikeMonster(m2);
    check("mesa: a struck glimmer's pack call never reaches a mesa",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("logos", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("logos", 12, 12, "mesa");
    const kin = s3.spawnMonster("logos", 15, 12, "mesa");
    s3.strikeMonster(u3);
    check("mesa: striking one mesa wakes no mesa kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("mesa: the pack's shared memory is NOT told to a mesa",
      u2.lastKnown === null && u2.mode === null);
    check("mesa: a mesa's sighting is never shared to the pack (no _noteSeen call-site names mesa)",
      !worldSrc.includes('m.kind === "mesa") this._noteSeen') &&
      !worldSrc.includes('"mesa") this._noteSeen'));
  }
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("logos", 12, 12, "mesa");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("mesa: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("mesa: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("logos", 20, 12, "mesa");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("mesa: a guarded REAR strike glances too (the shared rule — the frontal-only exception is the bracehold's alone)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  const stageMesa = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "mesa");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("mesa: a hunter at normal pace — twelve cells in twelve ticks (the pale hunter lane)",
    stageMesa(0) === 18, `gx=${stageMesa(0)}`);
  check("mesa: the snare reaches it at the standard factor — six cells in twelve ticks, short of the fox",
    stageMesa(999) === 24 && stageMesa(999) > stageMesa(0), `gx=${stageMesa(999)}`);
  check("mesa: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("mesa"));
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("logos", 12, 12, "mesa");
    u.engaged = false;
    u.phase = 0;
    check("mesa: it shows on phase 0 — one phase in three, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("mesa: it is hidden on phase 1 — visible phase 0 only (the default; no phase!=2 claim)", s.monsterVisible(u) === false);
    u.phase = 2;
    check("mesa: it is hidden on phase 2 — visible phase 0 only", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("logos", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("logos", 12, 12, "mesa");
    check("mesa: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("mesa: carrying never rewrites where it rose", u.nativeRealmId === "logos");
    for (let i = 0; i < 2; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("mesa: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("mesa: fallen abroad, its scar line names Logos Prime as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Logos Prime")));
  }
  check("mesa: the intro card stands under its own name",
    gameSrc.includes('mesa: { name: "THE MESA"') &&
    gameSrc.includes('if (kind === "mesa") return "mesa"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("mesa: its sounds — hurt tone 132 / noise 560, morph tone 136 / noise 550",
    gameSrc.includes("this.tone(132,") && gameSrc.includes('kind === "mesa" ? 136') &&
    gameSrc.includes('kind === "mesa" ? 550'));
  check("mesa: its mesh is a low wide flat-topped mesa body with a gold sandstone cap slab and NO PointLight of its own",
    gameSrc.includes('if (kind === "mesa")') &&
    gameSrc.includes("low, wide and flat-topped") &&
    gameSrc.includes("body.scale.set(1.5, 0.6, 1.3)") &&
    gameSrc.includes("new THREE.BoxGeometry(1.6, 0.16, 1.4)") &&
    gameSrc.includes("0xd9a441") &&
    !gameSrc.slice(gameSrc.indexOf("low, wide and flat-topped"), gameSrc.indexOf("low, wide and flat-topped") + 1600).includes("THREE.PointLight"));
}

