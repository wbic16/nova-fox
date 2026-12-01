

// --- THE MOSS (monster stream, EE 1607 design) -----------------------------
{
  console.log("\n== THE MOSS ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");

  check("moss: the rise hash is deterministic on the scroll's identity",
    mossRises("elven", 3, 5) === mossRises("elven", 3, 5) &&
    mossRises("elven", 3, 5) === (kernels.hash("elven|moss|3,5") % 4 === 0) &&
    mossRises("elven", 7, 2) === (kernels.hash("elven|moss|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (mossRises("elven", sx, sy)) rises++;
    check("moss: the rise hash says so about one time in four (elven)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  // Rise-chain ordering pin: the moss branch stands BEFORE the thicket branch (Elven).
  check("moss: the riseKind chain names mossRises BEFORE thicketRises (source ordering pin)",
    worldSrc.indexOf('realmId === "elven" && mossRises') >= 0 &&
    worldSrc.indexOf('realmId === "elven" && mossRises') < worldSrc.indexOf('realmId === "elven" && thicketRises'));
  {
    // Effective rates over the hash grid: Elven thicket = P(!moss && thicket) ~ 3/16.
    let elvenThicket = 0, elvenMoss = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++) {
      const mo = mossRises("elven", sx, sy);
      if (mo) elvenMoss++;
      if (!mo && thicketRises("elven", sx, sy)) elvenThicket++;
    }
    check("moss: in Elven the thicket's effective rise is 3/16 (moss branch first, independent hash words)",
      elvenThicket >= 24 && elvenThicket <= 72, `elvenThicket=${elvenThicket}/256 moss=${elvenMoss}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("elven", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "moss");
    check("moss: mosses rise in Elven Path scrolls", us.length > 0, `mosses=${us.length}`);
    check("moss: every scroll-open moss in Elven stands where its scroll's hash says so",
      us.every((m) => m.realmId === "elven" &&
        mossRises("elven-path", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("moss: Elven thickets that rose stand where moss said no and thicket said yes (ordering in the live chain)",
      s.monsters.filter((m) => m.kind === "thicket").every((m) =>
        !mossRises("elven-path", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N)) &&
        thicketRises("elven-path", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sW = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sW.getScroll("willow", sx, sy);
    check("moss: no moss rises in Nova Prime or Best Willow (sole native to Elven)",
      !sN.monsters.some((m) => m.kind === "moss") &&
      !sW.monsters.some((m) => m.kind === "moss"));
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("elven", 10, 10, "moss");
    s.spawnMonster("elven", 12, 10, "moss");
    s.spawnMonster("elven", 14, 10, "surface");
    check("moss: the realm surface count counts mosses", s._realmSurfaceCount("elven") === 3);
    const s2 = new Subspace();
    s2.getScroll("elven", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("elven", 200 + i, 200, "moss");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("elven", 7, 7);
    check("moss: a realm full of mosses is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 10, 10, "moss");
    check("moss: it rises with 3 hp, always a stalker (never a hunter)", u.hp === 3 && u.role === "stalker");
    check("moss: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("moss: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && u.alive && s.strikeMonster(u) === false && u.alive &&
      s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("elven", 12, 12, "moss");
    check("moss: one Star Lance (two strikes) leaves it at 1 hp; the second lance fells it (lance x2)",
      s.strikeMonster(u2) === false && u2.hp === 2 &&
      s.strikeMonster(u2) === false && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }
  check("moss: fight-clock tables — stages [9,20] Creeping/Spreading/Smothering, actions lunge/guard/spit, base 6",
    JSON.stringify(FIGHT_STAGE_TICKS.moss) === JSON.stringify([9, 20]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.moss) === JSON.stringify(["Creeping", "Spreading", "Smothering"]) &&
    JSON.stringify(MONSTER_ACTIONS.moss) === JSON.stringify(["lunge", "guard", "spit"]) &&
    FIGHT_ACTION_BASE_TICKS.moss === 6 &&
    monsterFightStage("moss", 8) === 0 && monsterFightStage("moss", 9) === 1 &&
    monsterFightStage("moss", 19) === 1 && monsterFightStage("moss", 20) === 2 &&
    monsterActionInterval("moss", 0) === 6 && monsterActionInterval("moss", 2) === 4);
  check("moss: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut/stratum/thicket/bloom/reach/pale/pillar/mesa precedent)",
    MONSTER_ACCEL.moss === undefined && monsterAccelFor({ kind: "moss" }) === 1.0);
  check("moss: the spit-range ternary is NOT extended — range 9 stays husk+withe+reach+mesa's; the moss spits the standard 11",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach" || m.kind === "mesa") ? 9 : 11;'));
  check("moss: NO monsterVisible branch of its own — the default phase-0 visibility (source pin)",
    !worldSrc.includes('m.kind === "moss") return'));
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 10, 10, "moss");
    const fox = { realmId: "elven", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("moss: its first fight action is the lunge (lunge leads the cycle — it strikes when it arrives)",
      evs.length >= 1 && evs[0].action === "lunge",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 14; i++) s.tick(fox);
    check("moss: it morphs on its fight clock — Smothering at 20 fight ticks",
      u.fightStage === 2 && u.fightTicks === 20, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 10, 10, "moss");
    s.tickCount = 100;
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 21, 10);
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("moss: its spit reaches at range 11 (the standard spit — no safe 10–11 band against it)", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 22, 10);
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("moss: its spit does NOT reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }
  // Solitary: NO pack strike-share and NO pack memory in EITHER direction —
  // and Elven's own pack kind (the thicket) neither wakes it nor is woken by it.
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "moss");
    const pal = s.spawnMonster("elven", 15, 12, "thicket");
    s.strikeMonster(u);
    check("moss: striking a moss wakes no pack — it is solitary (the thicket beside it sleeps on)",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("elven", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("elven", 12, 12, "thicket");
    const u2 = s2.spawnMonster("elven", 15, 12, "moss");
    s2.strikeMonster(m2);
    check("moss: a struck thicket's pack call never reaches a moss",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("elven", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("elven", 12, 12, "moss");
    const kin = s3.spawnMonster("elven", 15, 12, "moss");
    s3.strikeMonster(u3);
    check("moss: striking one moss wakes no moss kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("moss: the pack's shared memory is NOT told to a moss",
      u2.lastKnown === null && u2.mode === null);
    check("moss: a moss's sighting is never shared to the pack (no _noteSeen call-site names moss)",
      !worldSrc.includes('m.kind === "moss") this._noteSeen') &&
      !worldSrc.includes('"moss") this._noteSeen'));
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "moss");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("moss: a guarded strike glances — no damage, guard spent, no recoil (its guard beat eats the first blow)",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("moss: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("elven", 20, 12, "moss");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("moss: a guarded REAR strike glances too (the shared rule — the frontal-only exception is the bracehold's alone)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  const stageMoss = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "moss");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("moss: a stalker at normal pace — it closes and presses at the fox's side in twelve ticks (the stratum lane)",
    stageMoss(0) === 11, `gx=${stageMoss(0)}`);
  check("moss: the snare reaches it at the standard factor — twelve cells in twelve ticks, short of the fox",
    stageMoss(999) === 18 && stageMoss(999) > stageMoss(0), `gx=${stageMoss(999)}`);
  check("moss: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("moss"));
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "moss");
    u.engaged = false;
    u.phase = 0;
    check("moss: it shows on phase 0 — one phase in three, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("moss: it is hidden on phase 1 — visible phase 0 only (the default; no phase!=2 claim)", s.monsterVisible(u) === false);
    u.phase = 2;
    check("moss: it is hidden on phase 2 — visible phase 0 only", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "moss");
    check("moss: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("moss: carrying never rewrites where it rose", u.nativeRealmId === "elven");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("moss: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("moss: fallen abroad, its scar line names Elven Path as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Elven Path")));
  }
  check("moss: the intro card stands under its own name",
    gameSrc.includes('moss: { name: "THE MOSS"') &&
    gameSrc.includes('if (kind === "moss") return "moss"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("moss: its sounds — hurt tone 122 / noise 640 highpass, morph tone 124 / noise 440 lowpass",
    gameSrc.includes("this.tone(122,") && gameSrc.includes('kind === "moss" ? 124') &&
    gameSrc.includes('kind === "moss" ? 440') && gameSrc.includes("freq: 640"));
  check("moss: its mesh is a low wide mat body with a broken cap of moss slabs and NO PointLight of its own",
    gameSrc.includes('if (kind === "moss")') &&
    gameSrc.includes("low and wide like a mat") &&
    gameSrc.includes("body.scale.set(1.15, 0.5, 1.15)") &&
    gameSrc.includes("new THREE.BoxGeometry(0.34, 0.1, 0.34)") &&
    gameSrc.includes("0x7fae5a") &&
    !gameSrc.slice(gameSrc.indexOf("low and wide like a mat"), gameSrc.indexOf("low and wide like a mat") + 1600).includes("THREE.PointLight"));
}
