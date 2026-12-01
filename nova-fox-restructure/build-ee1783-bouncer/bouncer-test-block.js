// --- THE BOUNCER (monster stream, EE 1782 design, F-GAME-90 §4 item 4) -----
{
  console.log("\n== THE BOUNCER ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
  const { BOUNCER_APEX_HANG_MS, BOUNCER_BOUNCE_FRAMES, BOUNCER_FRAME_MS, BOUNCER_STRIPE_COUNT, BOUNCER_STRIPE_BASE_SPACING, BOUNCER_STRIPE_DRIFT, BOUNCER_SPRING_LEAD_MS, BOUNCER_SPRING_HZ, BOUNCER_SPRING_GAIN, BOUNCER_BOUNCE_HEIGHT, BOUNCER_LANDING_COMPRESSION } = WORLD;
  const bouncerRises = WORLD.bouncerRises || (() => false);
  const bouncerCycleMs = WORLD.bouncerCycleMs || (() => -1);
  const bouncerCycleIndexAt = WORLD.bouncerCycleIndexAt || (() => -1);
  const bouncerPhaseMsAt = WORLD.bouncerPhaseMsAt || (() => -1);
  const bouncerArcAt = WORLD.bouncerArcAt || (() => ({ cycle: -1, phaseMs: -1, height: -1, hanging: false, apex: false }));
  const bouncerMeshYOffsetAt = WORLD.bouncerMeshYOffsetAt || (() => -1);
  const bouncerCompressionAt = WORLD.bouncerCompressionAt || (() => -1);
  const bouncerStripeCount = WORLD.bouncerStripeCount || (() => -1);
  const bouncerStripeSpacingAt = WORLD.bouncerStripeSpacingAt || (() => -1);
  const bouncerStripeOffsetAt = WORLD.bouncerStripeOffsetAt || (() => -1);
  const bouncerNextLandingMs = WORLD.bouncerNextLandingMs || (() => -1);
  const bouncerSpringAtMs = WORLD.bouncerSpringAtMs || (() => -1);
  const bouncerSpringDue = WORLD.bouncerSpringDue || (() => -1);

  check("bouncer: kind id in the fight tables — stages [6,18] Crouched/Sprung/Loose, actions lunge/spit/guard, base 5",
    JSON.stringify(FIGHT_STAGE_TICKS.bouncer) === JSON.stringify([6, 18]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.bouncer) === JSON.stringify(["Crouched", "Sprung", "Loose"]) &&
    JSON.stringify(MONSTER_ACTIONS.bouncer) === JSON.stringify(["lunge", "spit", "guard"]) &&
    FIGHT_ACTION_BASE_TICKS.bouncer === 5 &&
    monsterFightStage("bouncer", 5) === 0 && monsterFightStage("bouncer", 6) === 1 &&
    monsterFightStage("bouncer", 18) === 2 &&
    monsterActionInterval("bouncer", 0) === 5 && monsterActionInterval("bouncer", 2) === 3);
  check("bouncer: the cast is now seventeen kinds — the sixteen shipped plus the bouncer alone",
    Object.keys(FIGHT_STAGE_TICKS).length === 17 && Object.keys(MONSTER_ACTIONS).length === 17);
  check("bouncer: all sixteen existing kinds' fight tables unchanged",
    JSON.stringify(FIGHT_STAGE_TICKS.surface) === "[4,14]" && JSON.stringify(FIGHT_STAGE_TICKS.husk) === "[12,28]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.flicker) === "[5,15]" && JSON.stringify(FIGHT_STAGE_TICKS.bracehold) === "[8,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.undercut) === "[4,14]" && JSON.stringify(FIGHT_STAGE_TICKS.stratum) === "[8,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.thicket) === "[6,16]" && JSON.stringify(FIGHT_STAGE_TICKS.withe) === "[7,18]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.bloom) === "[9,22]" && JSON.stringify(FIGHT_STAGE_TICKS.reach) === "[7,17]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.pale) === "[6,18]" && JSON.stringify(FIGHT_STAGE_TICKS.pillar) === "[10,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.mesa) === "[8,18]" && JSON.stringify(FIGHT_STAGE_TICKS.moss) === "[9,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.guardian) === "[10,24]" && JSON.stringify(FIGHT_STAGE_TICKS.wisp) === "[]" &&
    JSON.stringify(FIGHT_STAGE_NAMES.surface) === JSON.stringify(["Glimpse-true", "Kindled", "Unbound"]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.pale) === JSON.stringify(["Dusted", "Shaled", "Bared"]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.moss) === JSON.stringify(["Creeping", "Spreading", "Smothering"]) &&
    JSON.stringify(MONSTER_ACTIONS.husk) === JSON.stringify(["spit", "lunge", "brace"]) &&
    JSON.stringify(MONSTER_ACTIONS.guardian) === JSON.stringify(["shadow-spit", "roar"]) &&
    JSON.stringify(MONSTER_ACTIONS.wisp) === "[]" &&
    FIGHT_ACTION_BASE_TICKS.surface === 5 && FIGHT_ACTION_BASE_TICKS.husk === 7 && FIGHT_ACTION_BASE_TICKS.guardian === 6 &&
    FIGHT_ACTION_BASE_TICKS.wisp === 0 && FIGHT_ACTION_BASE_TICKS.mesa === 6 && FIGHT_ACTION_BASE_TICKS.moss === 6);
  check("bouncer: hp 2 — the flicker/mesa/pale class (monsterMaxHp and spawn agree)",
    monsterMaxHp("bouncer") === 2);
  check("bouncer: no MONSTER_ACCEL entry of its own — the default 1.0 accel",
    MONSTER_ACCEL.bouncer === undefined && monsterAccelFor({ kind: "bouncer" }) === 1.0);
  check("bouncer: NO monsterVisible branch of its own — the default phase-0 visibility (source pin)",
    !worldSrc.includes('m.kind === "bouncer") return'));
  check("bouncer: the spit-range ternary is NOT extended — the default range 11 stands (source pin)",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach" || m.kind === "mesa") ? 9 : 11;'));

  check("bouncer: the rise hash is deterministic on the scroll's identity",
    bouncerRises("nova-prime", 3, 5) === bouncerRises("nova-prime", 3, 5) &&
    bouncerRises("nova-prime", 3, 5) === (kernels.hash("nova-prime|bouncer|3,5") % 4 === 0) &&
    bouncerRises("nova-prime", 7, 2) === (kernels.hash("nova-prime|bouncer|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (bouncerRises("nova-prime", sx, sy)) rises++;
    check("bouncer: the rise hash says so about one time in four (nova-prime)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  check("bouncer: the riseKind chain names flickerRises BEFORE bouncerRises (source ordering pin — flicker keeps precedence in Nova Prime)",
    worldSrc.indexOf('realmId === "nova" && flickerRises') >= 0 &&
    worldSrc.indexOf('realmId === "nova" && bouncerRises') > worldSrc.indexOf('realmId === "nova" && flickerRises'));
  {
    // Effective rates over the hash grid: bouncer = P(!flicker && bouncer) = (4/5)(1/4) = 1/5.
    let eff = 0, flick = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++) {
      if (flickerRises("nova-prime", sx, sy)) flick++;
      else if (bouncerRises("nova-prime", sx, sy)) eff++;
    }
    check("bouncer: in Nova Prime its effective rise is 1/5 (flicker branch first, independent hash words)",
      eff >= 24 && eff <= 84, `eff=${eff}/256 flicker=${flick}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("nova", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "bouncer");
    check("bouncer: bouncers rise in Nova Prime scrolls", us.length > 0, `bouncers=${us.length}`);
    check("bouncer: every scroll-open bouncer in Nova Prime stands where flicker said no and its own hash said so",
      us.every((m) => m.realmId === "nova" &&
        !flickerRises("nova-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N)) &&
        bouncerRises("nova-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("bouncer: Nova Prime flickers that rose still stand where flickerRises says so (precedence in the live chain)",
      s.monsters.filter((m) => m.kind === "flicker").every((m) =>
        flickerRises("nova-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sL = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sL.getScroll("logos", sx, sy);
    const sA = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sA.getScroll("ashfall", sx, sy);
    check("bouncer: no bouncer rises in Logos Prime or Ashfall (sole native to Nova Prime)",
      !sL.monsters.some((m) => m.kind === "bouncer") &&
      !sA.monsters.some((m) => m.kind === "bouncer"));
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("nova", 10, 10, "bouncer");
    s.spawnMonster("nova", 12, 10, "bouncer");
    s.spawnMonster("nova", 14, 10, "surface");
    check("bouncer: the realm surface count counts bouncers", s._realmSurfaceCount("nova") === 3);
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("nova", 200 + i, 200, "bouncer");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("nova", 7, 7);
    check("bouncer: a realm full of bouncers is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 10, 10, "bouncer");
    check("bouncer: it rises with 2 hp, always a hunter (never a stalker)", u.hp === 2 && u.role === "hunter");
    check("bouncer: one bare strike holds, the second fells it (sword x2)",
      s.strikeMonster(u) === false && u.alive && s.strikeMonster(u) === true && !u.alive);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 10, 10, "bouncer");
    const fox = { realmId: "nova", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("bouncer: its first fight action is the lunge (lunge leads the cycle)",
      evs.length >= 1 && evs[0].action === "lunge",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 12; i++) s.tick(fox);
    check("bouncer: it morphs on its fight clock — Loose at 18 fight ticks",
      u.fightStage === 2 && u.fightTicks === 18, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 10, 10, "bouncer");
    s.tickCount = 100;
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 21, 10);
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("bouncer: its spit reaches at the default range 11", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 22, 10);
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("bouncer: its spit does NOT reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }
  // Solitary: NO pack strike-share and NO pack memory in EITHER direction.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "bouncer");
    const pal = s.spawnMonster("nova", 15, 12, "surface");
    s.strikeMonster(u);
    check("bouncer: striking a bouncer wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("nova", 12, 12, "surface");
    const u2 = s2.spawnMonster("nova", 15, 12, "bouncer");
    s2.strikeMonster(m2);
    check("bouncer: a struck glimmer's pack call never reaches a bouncer",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("nova", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("nova", 12, 12, "bouncer");
    const kin = s3.spawnMonster("nova", 15, 12, "bouncer");
    s3.strikeMonster(u3);
    check("bouncer: striking one bouncer wakes no bouncer kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("bouncer: the pack's shared memory is NOT told to a bouncer",
      u2.lastKnown === null && u2.mode === null);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "bouncer");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("bouncer: a guarded strike glances — no damage, guard spent, no recoil (the shared guard rule)",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("bouncer: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "bouncer");
    u.engaged = false;
    u.phase = 0;
    check("bouncer: it shows on phase 0 — one phase in three, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("bouncer: it is hidden on phase 1 — visible phase 0 only (the default)", s.monsterVisible(u) === false);
    u.phase = 2;
    check("bouncer: it is hidden on phase 2 — visible phase 0 only", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("ashfall", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "bouncer");
    check("bouncer: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "ashfall", 40, 41) === true && u.realmId === "ashfall");
    check("bouncer: carrying never rewrites where it rose", u.nativeRealmId === "nova");
    for (let i = 0; i < 2; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("ashfall", bx, bz) + 1;
    check("bouncer: on death it leaves the scar, and only the scar (no drop system)",
      !u.alive && s.getOverride("ashfall", bx, by, bz) === BLOCK.SCAR);
    check("bouncer: fallen abroad, its scar line names Nova Prime as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Nova Prime")));
  }

  // --- The measures (world.js constants + pure helpers) ---------------------
  check("bouncer: the pinned measures — apex hang 350 ms, prime 47-frame cycle, stripe drift x1.02, spring lead 180 ms",
    BOUNCER_APEX_HANG_MS === 350 && BOUNCER_BOUNCE_FRAMES === 47 && BOUNCER_STRIPE_DRIFT === 1.02 &&
    BOUNCER_SPRING_LEAD_MS === 180 &&
    [2, 3, 5, 7, 11, 13, 17, 23].every((p) => BOUNCER_BOUNCE_FRAMES % p !== 0));
  check("bouncer: the bounce cycle is 47 frames long and the clock wraps on it",
    bouncerCycleMs() === BOUNCER_BOUNCE_FRAMES * BOUNCER_FRAME_MS &&
    bouncerCycleIndexAt(0) === 0 && bouncerCycleIndexAt(bouncerCycleMs()) === 1 &&
    bouncerPhaseMsAt(bouncerCycleMs() + 5) === 5);
  {
    const cyc = bouncerCycleMs();
    const leg = (cyc - BOUNCER_APEX_HANG_MS) / 2;
    check("bouncer: the arc rises, hangs at the apex for the full 350 ms, then falls",
      bouncerArcAt(0).height === 0 && bouncerArcAt(0).hanging === false &&
      bouncerArcAt(leg + 1).hanging === true && bouncerArcAt(leg + 1).height === 1 &&
      bouncerArcAt(leg + 349).hanging === true && bouncerArcAt(leg + 349).height === 1 &&
      bouncerArcAt(leg + 351).hanging === false && bouncerArcAt(leg + 351).height < 1 &&
      bouncerArcAt(cyc - 1).height < 0.05 &&
      Math.abs(bouncerMeshYOffsetAt(leg + 100) - BOUNCER_BOUNCE_HEIGHT) < 1e-9);
  }
  check("bouncer: he lands without compression — the compression read is 0 at every phase, and syncBouncer writes no scale",
    BOUNCER_LANDING_COMPRESSION === 0 && bouncerCompressionAt(0) === 0 &&
    bouncerCompressionAt(bouncerCycleMs() - 1) === 0 && bouncerCompressionAt(12345) === 0 &&
    !gameSrc.slice(gameSrc.indexOf("function syncBouncer"), gameSrc.indexOf("function syncMonsterMeshes")).includes("scale"));
  {
    // MESH-ONLY: in world.js the bounce arc is read nowhere outside
    // its own measures block; in game3.js its only reader is syncBouncer.
    const bStart = worldSrc.indexOf("THE BOUNCER (F-GAME-90");
    const bEnd = worldSrc.indexOf("THE BRACEHOLD: its own pace");
    const outside = worldSrc.slice(0, bStart) + worldSrc.slice(bEnd);
    const sb = gameSrc.slice(gameSrc.indexOf("function syncBouncer"), gameSrc.indexOf("function syncMonsterMeshes"));
    check("bouncer: the bounce is mesh-only — no movement, velocity, accel, position or fight code reads the arc (source pin)",
      bStart >= 0 && bEnd > bStart &&
      !outside.includes("bouncerArcAt") && !outside.includes("bouncerMeshYOffsetAt") && !outside.includes("BOUNCER_BOUNCE") &&
      sb.includes("bouncerArcAt(now)") && sb.includes("bouncerMeshYOffsetAt(now)") &&
      (gameSrc.match(/bouncerArcAt\(/g) || []).length === 1 &&
      (gameSrc.match(/bouncerMeshYOffsetAt\(/g) || []).length === 1 &&
      !sb.includes("m.px") && !sb.includes("m.vx") && !sb.includes("strikeMonster") && !sb.includes("spawnMonster"));
  }
  check("bouncer: the stripe count is constant and the spacing drifts x1.02 per bounce, accumulating",
    BOUNCER_STRIPE_COUNT > 0 && bouncerStripeCount() === BOUNCER_STRIPE_COUNT &&
    Math.abs(bouncerStripeSpacingAt(0) - BOUNCER_STRIPE_BASE_SPACING) < 1e-12 &&
    Math.abs(bouncerStripeSpacingAt(1) - BOUNCER_STRIPE_BASE_SPACING * 1.02) < 1e-12 &&
    Math.abs(bouncerStripeSpacingAt(3) - BOUNCER_STRIPE_BASE_SPACING * Math.pow(1.02, 3)) < 1e-12 &&
    Math.abs(bouncerStripeOffsetAt(0, 5) + bouncerStripeOffsetAt(BOUNCER_STRIPE_COUNT - 1, 5)) < 1e-9);
  check("bouncer: the spring sounds exactly 180 ms before the landing it belongs to, exactly once per bounce",
    bouncerSpringAtMs(0) === bouncerNextLandingMs(0) - BOUNCER_SPRING_LEAD_MS &&
    bouncerSpringAtMs(100) === bouncerNextLandingMs(100) - 180 &&
    bouncerSpringDue(bouncerSpringAtMs(0) - 1, -1) === -1 &&
    bouncerSpringDue(bouncerSpringAtMs(0), -1) === 0 &&
    bouncerSpringDue(bouncerSpringAtMs(0), 0) === -1 &&
    bouncerSpringDue(bouncerSpringAtMs(bouncerCycleMs()), 0) === 1);
  check("bouncer: sync source — syncBouncer beside syncPrince, spring Map-gated and fired from the sync, dispatched in syncMonsterMeshes",
    gameSrc.includes("function syncBouncer") &&
    gameSrc.indexOf("function syncBouncer") > gameSrc.indexOf("function syncPrince") &&
    gameSrc.includes("const bouncerSpringAt = new Map()") &&
    gameSrc.includes("bouncerSpringDue(now, bouncerSpringAt.get(m.id))") &&
    gameSrc.includes("sfx.bouncerSpring()") &&
    gameSrc.includes('if (m.kind === "bouncer") syncBouncer(m, mesh, now, dt);'));
  check("bouncer: mesh source — individually modelled stripes, spring-coil hindquarters, articulated tail chain, NO PointLight of its own",
    gameSrc.includes('if (kind === "bouncer")') &&
    gameSrc.includes("for (let i = 0; i < BOUNCER_STRIPE_COUNT; i++)") &&
    gameSrc.includes("bouncerStripeOffsetAt(i, 0)") &&
    gameSrc.includes("g.userData.bouncerStripes") && gameSrc.includes("g.userData.bouncerTail") &&
    gameSrc.includes("THREE.TorusGeometry") &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "bouncer")'), gameSrc.indexOf("g.userData.mats = mats")).includes("THREE.PointLight"));
  check("bouncer: the intro card stands under its own name, with the hang teaching",
    gameSrc.includes('bouncer: { name: "THE BOUNCER"') &&
    gameSrc.includes("strike on the hang, never on the rise") &&
    gameSrc.includes('if (kind === "bouncer") return "bouncer"'));
  check("bouncer: its sounds — hurt tone 146 / noise 720, morph tone 142 / noise 660, and the bespoke spring voice",
    gameSrc.includes('kind === "bouncer"') && gameSrc.includes("this.tone(146,") &&
    gameSrc.includes("freq: 720") &&
    gameSrc.includes('kind === "bouncer" ? 142') && gameSrc.includes('kind === "bouncer" ? 660') &&
    gameSrc.includes("bouncerSpring()") && gameSrc.includes("BOUNCER_SPRING_HZ") &&
    gameSrc.includes("this.stats.bouncerSprings"));
}
